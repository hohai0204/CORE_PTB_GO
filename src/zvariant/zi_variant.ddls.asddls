@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'View entity for collect Variant'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZI_VARIANT
  as select from ZR_VARIANT
  association [1..*] to ZI_VARIANT_I as _Item on $projection.VariantName = _Item.VariantName
{
  key VariantName,
  key _Item.Line,
      VariantDescription,
      _Item.Zoption   as VarOption,
      _Item.Zsign     as VarSign,
      _Item.Zlow      as VarLow,
      _Item.Zhigh     as VarHigh,
      _Item.ValueDesc as ValueDesc,
      
      CreatedBy,
      CreatedAt,
      LocalLastChangedBy,
      LocalLastChangedAt,
      LastChangedAt
}
