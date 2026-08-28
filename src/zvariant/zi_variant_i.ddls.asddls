@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'View Entity for ZTB_VARIANT_I'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZI_VARIANT_I
  as select from ztb_variant_i
  association to parent ZR_VARIANT as _Header on $projection.VariantName = _Header.VariantName
{
  key variant_name          as VariantName,
  key line                  as Line,
      zoption               as Zoption,
      zsign                 as Zsign,
      zlow                  as Zlow,
      zhigh                 as Zhigh,
      value_desc            as ValueDesc,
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
      _Header // Make association public
}
