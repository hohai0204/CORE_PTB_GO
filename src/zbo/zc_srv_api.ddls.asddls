@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: '###GENERATED Core Data Service Entity'
}
@ObjectModel: {
  sapObjectNodeType.name: 'ZSRV_API'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_SRV_API
  provider contract transactional_query
  as projection on ZR_SRV_API
  association [1..1] to ZR_SRV_API as _BaseEntity on $projection.ServiceID = _BaseEntity.ServiceID
{
  key ServiceID,
      ServiceName,
      CommScenario,
      OutboundSrv,
      CommSystemID,
      DestinationName,
      ServiceInstanceName,
      _AuthModeText.Description as Description,
      @Consumption.valueHelpDefinition: [{
        entity: { name : 'ZI_AUTH_MODE_F4', element: 'Type' },
        useForValidation: true
      }]
      @ObjectModel.text.element: [ 'Description' ]
      AuthMode,
      AuthUser,
      AuthPass,
      AuthToken,
      Note,
      IsCloudDest,
      IsCommArr,
      IsActive,
      @Semantics: {
        user.createdBy: true
      }
      CreatedBy,
      @Semantics: {
        systemDateTime.createdAt: true
      }
      CreatedAt,
      @Semantics: {
        user.localInstanceLastChangedBy: true
      }
      LocalLastChangedBy,
      @Semantics: {
        systemDateTime.localInstanceLastChangedAt: true
      }
      LocalLastChangedAt,
      @Semantics: {
        systemDateTime.lastChangedAt: true
      }
      LastChangedAt,
      _BaseEntity
}
