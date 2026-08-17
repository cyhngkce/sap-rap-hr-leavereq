@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Employee Interface View'
@Metadata.ignorePropagatedAnnotations: false
@ObjectModel.usageType:{
 serviceQuality: #X,
 sizeCategory: #L,
 dataClass: #MASTER
} 
define view entity ZI_Employee_KS
 as select from zhr_employee_ks as Employee
 inner join zhr_departmentks as Department
 on Employee.department_id = Department.department_id
 left outer join ZI_LeaveAgg_KS as LeaveAgg
 on Employee.employee_uuid = LeaveAgg.EmployeeUuid
{
  key Employee.employee_uuid  as EmployeeUuid,
      Employee.employee_id    as EmployeeId,

      Employee.department_id      as DepartmentId,
      Department.department_name  as DepartmentName,

      Employee.first_name as FirstName,
      Employee.last_name  as LastName,

      -- Hesaplanan: Ad Soyad
      concat_with_space( Employee.first_name,
                         Employee.last_name, 1 ) as FullName,

      Employee.email              as Email,
      Employee.job_title          as JobTitle,
      Employee.hire_date          as HireDate,
      Employee.annual_leave_quota as AnnualLeaveQuota,
      Employee.salary_currency    as SalaryCurrency,

      @Semantics.amount.currencyCode: 'SalaryCurrency'
      Employee.monthly_salary as MonthlySalary,

      Employee.is_active as IsActive,

      -- Hesaplanan: Kullanılan İzin (onaylı + kotadan düşen)
      cast(
        coalesce( LeaveAgg.UsedLeaveDays, cast( 0 as abap.dec(5,1) ) )
      as abap.dec(5,1) ) as UsedLeaveDays,

      -- Hesaplanan: Kalan İzin
      cast(
        Employee.annual_leave_quota
        - coalesce( LeaveAgg.UsedLeaveDays, cast( 0 as abap.dec(5,1) ) )
      as abap.dec(5,1) ) as RemainingLeaveDays,

      -- Hesaplanan: İzin Kullanım % (sıfıra bölme koruması!)
      cast(
        case Employee.annual_leave_quota
          when cast( 0 as abap.dec(5,1) )
            then cast( 0 as abap.dec(5,2) )
          else cast(
                 coalesce( LeaveAgg.UsedLeaveDays, cast( 0 as abap.dec(5,1) ) )
                 / Employee.annual_leave_quota * 100
               as abap.dec(5,2) )
        end
      as abap.dec(5,2) ) as LeaveUsagePct,

      -- Hesaplanan: İzin Criticality
      -- >= %90 kırmızı(1), >= %60 sarı(2), altı yeşil(3)
      cast(
        case
          when Employee.annual_leave_quota > 0
           and ( coalesce( LeaveAgg.UsedLeaveDays, 0 )
                 / Employee.annual_leave_quota * 100 ) >= 90
            then 1
          when Employee.annual_leave_quota > 0
           and ( coalesce( LeaveAgg.UsedLeaveDays, 0 )
                 / Employee.annual_leave_quota * 100 ) >= 60
            then 2
          else 3
        end
      as abap.int1 ) as LeaveCriticality,

      -- Hesaplanan: Aktiflik Criticality
      case Employee.is_active
        when 'X' then 3
        else          1
      end as ActiveCriticality,

      -- Admin alanları
      Employee.created_by as CreatedBy,
      Employee.created_at as CreatedAt,
      Employee.changed_by as ChangedBy,
      Employee.changed_at as ChangedAt
    
}
