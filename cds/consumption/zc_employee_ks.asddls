@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Employee Consumption View'
@Metadata.ignorePropagatedAnnotations: false
@UI.createHidden: false
@UI.updateHidden: false
@UI.deleteHidden: false
@UI.headerInfo: {
 typeName: 'Personel',
 typeNamePlural: 'Personeller',
 title: {
 type: #STANDARD,
 value: 'FullName'
 },
 description: {
 type: #STANDARD,
 value: 'EmployeeId'
 }
}
define root view entity ZC_Employee_KS
 as select from ZI_Employee_KS
 composition [0..*] of ZC_LeaveRequest_ks as _LeaveRequest
 association [1..1] to ZC_Department_KS as _Department
 on $projection.DepartmentId = _Department.DepartmentId
{
 @UI.facet: [
        {
          id: 'KPI_LeaveUsage',
          purpose: #HEADER,
          type: #DATAPOINT_REFERENCE,
          targetQualifier: 'LeaveUsageKPI',
          position: 10,
          label: 'İzin Kullanımı'
        },
        {
          id: 'KPI_Remaining',
          purpose: #HEADER,
          type: #DATAPOINT_REFERENCE,
          targetQualifier: 'RemainingKPI',
          position: 20,
          label: 'Kalan İzin'
        },
        {
          id: 'GeneralInfo',
          type: #COLLECTION,
          label: 'Personel Ana Verileri',
          position: 10
        },
        {
          id: 'PersonalFields',
          type: #FIELDGROUP_REFERENCE,
          targetQualifier: 'PersonalInfo',
          label: 'Kişisel Bilgiler',
          parentId: 'GeneralInfo',
          position: 10
        },
        {
          id: 'OrgFields',
          type: #FIELDGROUP_REFERENCE,
          targetQualifier: 'OrgInfo',
          label: 'Organizasyon Bilgileri',
          parentId: 'GeneralInfo',
          position: 20
        },
        {
          id: 'LeaveFields',
          type: #FIELDGROUP_REFERENCE,
          targetQualifier: 'LeaveInfo',
          label: 'İzin Bilgileri',
          parentId: 'GeneralInfo',
          position: 30
        },
        {
          id: 'LeaveRequestTab',
          type: #LINEITEM_REFERENCE,
          targetElement: '_LeaveRequest',
          label: 'İzin Talepleri',
          position: 20
        }
      ]
      @UI.hidden: true
  key EmployeeUuid,

      @UI.lineItem:   [{ position: 10, label: 'Sicil No' }]
      @UI.fieldGroup: [{ qualifier: 'PersonalInfo', position: 10 }]
      EmployeeId,

      @UI.selectionField: [{ position: 10 }]
      @UI.fieldGroup: [{ qualifier: 'OrgInfo', position: 10, label: 'Departman' }]
      @Consumption.valueHelpDefinition: [{
        entity: { name: 'ZI_Department_KS', element: 'DepartmentId' },
        additionalBinding: [{
          localElement: 'DepartmentName',
          element: 'DepartmentName',
          usage: #RESULT
        }]
      }]
      DepartmentId,

      @UI.lineItem: [{ position: 30, label: 'Departman' }]
      DepartmentName,

      @UI.fieldGroup: [{ qualifier: 'PersonalInfo', position: 20, label: 'Ad' }]
      FirstName,

      @UI.fieldGroup: [{ qualifier: 'PersonalInfo', position: 30, label: 'Soyad' }]
      LastName,

      @UI.lineItem: [{ position: 20, label: 'Ad Soyad' }]
      FullName,

      @UI.fieldGroup: [{ qualifier: 'PersonalInfo', position: 40, label: 'E-posta' }]
      Email,

      @UI.lineItem:   [{ position: 40, label: 'Ünvan' }]
      @UI.fieldGroup: [{ qualifier: 'OrgInfo', position: 20, label: 'Ünvan' }]
      JobTitle,

      @UI.lineItem:   [{ position: 50, label: 'İşe Giriş' }]
      @UI.fieldGroup: [{ qualifier: 'OrgInfo', position: 30, label: 'İşe Giriş Tarihi' }]
      HireDate,

      @UI.fieldGroup: [{ qualifier: 'LeaveInfo', position: 10, label: 'Yıllık İzin Hakkı' }]
      AnnualLeaveQuota,

      @UI.hidden: true
      SalaryCurrency,

      @UI.fieldGroup: [{ qualifier: 'OrgInfo', position: 40, label: 'Aylık Maaş' }]
      MonthlySalary,

      @UI.selectionField: [{ position: 20 }]
      @UI.lineItem: [{
        position: 80,
        label: 'Aktif',
        criticality: 'ActiveCriticality'
      }]
      @UI.fieldGroup: [{ qualifier: 'OrgInfo', position: 50, label: 'Aktif' }]
      IsActive,

      @UI.fieldGroup: [{ qualifier: 'LeaveInfo', position: 20, label: 'Kullanılan İzin' }]
      UsedLeaveDays,

      @UI.lineItem: [{ position: 60, label: 'Kalan İzin (Gün)' }]
      @UI.dataPoint: {
        qualifier: 'RemainingKPI',
        title: 'Kalan İzin (Gün)'
      }
      RemainingLeaveDays,

      @UI.lineItem: [{
        position: 70,
        label: 'İzin Kullanım %',
        criticality: 'LeaveCriticality'
      }]
      @UI.dataPoint: {
        qualifier: 'LeaveUsageKPI',
        title: 'İzin Kullanım Oranı',
        targetValue: 100,
        visualization: #PROGRESS,
        criticality: 'LeaveCriticality'
      }
      LeaveUsagePct,

      @UI.hidden: true
      LeaveCriticality,
      @UI.hidden: true
      ActiveCriticality,
      @UI.hidden: true
      CreatedBy,
      @UI.hidden: true
      CreatedAt,
      @UI.hidden: true
      ChangedBy,
      @UI.hidden: true
      ChangedAt,

      /* Association'lar */
      _LeaveRequest,
      _Department
}
