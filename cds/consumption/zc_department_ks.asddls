@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Department Consumption View'
@Metadata.ignorePropagatedAnnotations: true
@UI.headerInfo: {
 typeName: 'Departman',
 typeNamePlural: 'Departmanlar',
 title: {
 type: #STANDARD,
 value: 'DepartmentName'
 },
 description: {
 type: #STANDARD,
 value: 'DepartmentId'
 }
}
define root view entity ZC_Department_KS
 as select from ZI_Department_KS
{
 @UI.lineItem: [{ position: 10, label: 'Departman Kodu' }]
 key DepartmentId,
 @UI.lineItem: [{ position: 20, label: 'Departman Adı' }]
 DepartmentName,
 @UI.lineItem: [{ position: 30, label: 'Masraf Yeri' }]
 CostCenter,
 @UI.lineItem: [{ position: 40, label: 'Lokasyon' }]
 Location,
 @UI.lineItem: [{ position: 50, label: 'Aktif' }]
 IsActive,
 @UI.hidden: true
 CreatedBy,
 @UI.hidden: true
 CreatedAt,
 @UI.hidden: true
 ChangedBy,
 @UI.hidden: true
 ChangedAt
}
