@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'View entity Payment Diff Reason for F4'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #A,
    sizeCategory: #S,
    dataClass: #CUSTOMIZING
}
@Search.searchable: true
@Consumption.ranked: true
define view entity ZI_PaymentDiffReasonVH
  as select from I_PaymentDifferenceReasonT
{
  key CompanyCode,
      @ObjectModel.text.element: ['PaymentDifferenceReasonDesc']
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
  key PaymentDifferenceReason,

      @UI.hidden: true
      @Semantics.language:true
  key Language,

      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #LOW
      @Semantics.text: true
      @Semantics.language:true
      PaymentDifferenceReasonDesc
}
