@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Leave Request Interface View'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
 serviceQuality: #X,
 sizeCategory: #L,
 dataClass: #TRANSACTIONAL
}
define view entity ZI_LeaveRequest_KS
 as select from zhr_leave_req_ks as LeaveReq
 inner join zhr_ltype_vh_ks as LType
 on LeaveReq.leave_type = LType.leave_type
{
  key LeaveReq.leave_uuid    as LeaveUuid,
      LeaveReq.employee_uuid as EmployeeUuid,
      LeaveReq.leave_id      as LeaveId,

      LeaveReq.leave_type    as LeaveType,

      -- İzin tipi bilgileri (JOIN'den)
      LType.type_text        as TypeText,
      LType.affects_quota    as AffectsQuota,

      LeaveReq.start_date    as StartDate,
      LeaveReq.end_date      as EndDate,
      LeaveReq.leave_days    as LeaveDays,
      LeaveReq.status        as Status,

      -- Hesaplanan: Durum Metni
      cast(
        case LeaveReq.status
          when 'N' then 'Yeni'
          when 'A' then 'Onaylandı'
          when 'R' then 'Reddedildi'
          else          'Bilinmiyor'
        end
      as abap.char(20) ) as StatusText,

      -- Hesaplanan: Durum Criticality (1=kırmızı, 2=sarı, 3=yeşil)
      cast(
        case LeaveReq.status
          when 'A' then 3
          when 'R' then 1
          else          2
        end
      as abap.int1 ) as StatusCriticality,

      LeaveReq.note_text  as NoteText,

      -- Admin alanları
      LeaveReq.created_by as CreatedBy,
      LeaveReq.created_at as CreatedAt,
      LeaveReq.changed_by as ChangedBy,
      LeaveReq.changed_at as ChangedAt
  
}
