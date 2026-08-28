@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'View entity for ZTB_TAX_CODE'
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZI_TAX_CODE
  as select from ztb_tax_code
  association to parent ZR_TAX_GROUP as _root on _root.Type = $projection.Type
                                              and _root.TaxGroupId = $projection.TaxGroupId
{
  key type                  as Type,
  key tax_group_id          as TaxGroupId,
  key tax_code              as TaxCode,
      created_by            as CreatedBy,
      created_at            as CreatedAt,
      local_last_changed_by as LocalLastChangedBy,
      local_last_changed_at as LocalLastChangedAt,
      last_changed_at       as LastChangedAt,
      _root
}
