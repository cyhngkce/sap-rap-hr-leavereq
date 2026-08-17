@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Leave Aggregation View'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
 serviceQuality: #X,
 sizeCategory: #L,
 dataClass: #TRANSACTIONAL
}
define view entity ZI_LeaveAgg_KS
 as select from zhr_leave_req_ks as LeaveReq
 inner join zhr_ltype_vh_ks as LType
 on LeaveReq.leave_type = LType.leave_type
{
 key LeaveReq.employee_uuid as EmployeeUuid,
 @DefaultAggregation: #SUM
 sum( LeaveReq.leave_days ) as UsedLeaveDays
}
where LeaveReq.status = 'A' -- sadece ONAYLI izinler
 and LType.affects_quota = 'X' -- sadece kotadan düşen tipler
group by LeaveReq.employee_uuid
