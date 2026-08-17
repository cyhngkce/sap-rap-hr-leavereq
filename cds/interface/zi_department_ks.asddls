@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Department Interface View'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
 serviceQuality: #X,
 sizeCategory: #S,
 dataClass: #MASTER
}
define view entity ZI_Department_KS
 as select from zhr_departmentks
{
 key department_id as DepartmentId,
 department_name as DepartmentName,
 cost_center as CostCenter,
 location as Location,
 is_active as IsActive,
 created_by as CreatedBy,
 created_at as CreatedAt,
 changed_by as ChangedBy,
 changed_at as ChangedAt
}
