@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Leave Type Value Help'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
 serviceQuality: #X,
 sizeCategory: #S,
 dataClass: #MIXED
}
define view entity ZI_LeaveType_ks
 as select from zhr_ltype_vh_ks
{
 key leave_type as LeaveType,
 type_text as TypeText,
 affects_quota as AffectsQuota
}
