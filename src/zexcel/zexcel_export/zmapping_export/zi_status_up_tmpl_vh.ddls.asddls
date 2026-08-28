@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'View value help status'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZI_STATUS_UP_TMPL_VH as select from DDCDS_CUSTOMER_DOMAIN_VALUE_T( p_domain_name: 'ZDO_STATUS_ULTMPL' )
{
      @UI.lineItem: [{ position: 10, importance: #HIGH }]
      @UI.hidden: true
  key domain_name,
      @UI.hidden: true
      @UI.lineItem: [{ position: 20, importance: #MEDIUM }]
  key value_position,
      @UI.lineItem: [{ position: 30, importance: #MEDIUM }]
      @Semantics.language: true
      @EndUserText.label: 'Language'
  key language,
      @UI.lineItem: [{ position: 40, importance: #HIGH, label: 'Status' }]
      @UI.identification: [{ label: 'Status' }]
      @ObjectModel.text.element: [ 'description' ]
      value_low as Status,
      @UI.lineItem: [{ position: 50, importance: #MEDIUM, label: 'Description' }]
      @Semantics.text: true
      @EndUserText.label: 'Short Description'
      text      as description
}
