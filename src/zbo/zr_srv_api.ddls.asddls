@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZSRV_API'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZR_SRV_API
  as select from ztb_srv_api as ServiceApi
  association [0..1] to ZI_AUTH_MODE_F4 as _AuthModeText on $projection.AuthMode = _AuthModeText.Type
{
  key service_id            as ServiceID,
      service_name          as ServiceName,
      comm_scenario         as CommScenario,
      outbound_srv          as OutboundSrv,
      comm_system_id        as CommSystemID,
      destination_name      as DestinationName,
      service_instance_name as ServiceInstanceName,
      auth_mode             as AuthMode,
      auth_user             as AuthUser,
      auth_pass             as AuthPass,
      auth_token            as AuthToken,
      note                  as Note,
      is_cloud_dest         as IsCloudDest,
      is_comm_arr           as IsCommArr,
      is_active             as IsActive,
      @Semantics.user.createdBy: true
      created_by            as CreatedBy,
      @Semantics.systemDateTime.createdAt: true
      created_at            as CreatedAt,
      @Semantics.user.localInstanceLastChangedBy: true
      local_last_changed_by as LocalLastChangedBy,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      local_last_changed_at as LocalLastChangedAt,
      @Semantics.systemDateTime.lastChangedAt: true
      last_changed_at       as LastChangedAt,
      _AuthModeText
      
}
