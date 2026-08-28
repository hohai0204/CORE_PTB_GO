@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Value Help for Auth Mode'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@ObjectModel.resultSet.sizeCategory: #XS // add this one for Drop down list
define view entity ZI_AUTH_MODE_F4
  as select from ZI_DOMAIN_F4( p_domain_name : 'ZDO_AUTH_MODE' )
{

      @ObjectModel.text.element: ['Description']
  key value_low as Type,

      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.8
      @Semantics.text: true
      @EndUserText.label: 'Text'
      text      as Description
}
where
  language = $session.system_language
