@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Leave Request Consumption View'
@Metadata.ignorePropagatedAnnotations: true
@UI.headerInfo: {
 typeName: 'İzin Talebi',
 typeNamePlural: 'İzin Talepleri',
 title: {
 type: #STANDARD,
 value: 'LeaveId'
 },
 description: {
 type: #STANDARD, 
 value: 'LeaveId'
 }
}
define view entity ZC_LeaveRequest_ks
 as select from ZI_LeaveRequest_KS
 association to parent ZC_Employee_KS as _Employee
on $projection.EmployeeUuid = _Employee.EmployeeUuid
  association [1..1] to ZI_LeaveType_ks as _LeaveType
    on $projection.LeaveType = _LeaveType.LeaveType
{
      @UI.facet: [
        {
          id: 'LeaveInfo',
          type: #FIELDGROUP_REFERENCE,
          targetQualifier: 'LeaveDetails',
          label: 'İzin Bilgileri',
          position: 10
        }
      ]
      @UI.hidden: true
  key LeaveUuid,

      @UI.hidden: true
      EmployeeUuid,

      @UI.lineItem:  [{ position: 10, label: 'Talep No' }]
      @UI.fieldGroup: [{ qualifier: 'LeaveDetails', position: 10 }]
      LeaveId,

      @UI.lineItem:  [{ position: 20, label: 'İzin Tipi' }]
      @UI.fieldGroup: [{ qualifier: 'LeaveDetails', position: 20 }]
      @Consumption.valueHelpDefinition: [{
        entity: { name: 'ZI_LeaveType_KS', element: 'LeaveType' },
        additionalBinding: [{
          localElement: 'TypeText',
          element: 'TypeText',
          usage: #RESULT
        }]
      }]
      LeaveType,

      @UI.lineItem: [{ position: 30, label: 'Tip Açıklaması' }]
      TypeText,

      @UI.hidden: true
      AffectsQuota,

      @UI.lineItem:  [{ position: 40, label: 'Başlangıç' }]
      @UI.fieldGroup: [{ qualifier: 'LeaveDetails', position: 30 }]
      StartDate,

      @UI.lineItem:  [{ position: 50, label: 'Bitiş' }]
      @UI.fieldGroup: [{ qualifier: 'LeaveDetails', position: 40 }]
      EndDate,

      @UI.lineItem:  [{ position: 60, label: 'Gün' }]
      @UI.fieldGroup: [{ qualifier: 'LeaveDetails', position: 50 }]
      LeaveDays,

      @UI.hidden: true
      Status,

      @UI.lineItem: [{
        position: 70,
        label: 'Durum',
        criticality: 'StatusCriticality'
      }]
      StatusText,

      @UI.hidden: true
      StatusCriticality,

      @UI.lineItem:  [{ position: 80, label: 'Açıklama' }]
      @UI.fieldGroup: [{ qualifier: 'LeaveDetails', position: 60 }]
      NoteText,

      @UI.hidden: true
      CreatedBy,
      @UI.hidden: true
      CreatedAt,
      @UI.hidden: true
      ChangedBy,
      @UI.hidden: true
      ChangedAt as LastChangedAt,

      /* Association'lar */
      _Employee,
      _LeaveType
}
 