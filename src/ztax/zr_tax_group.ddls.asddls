@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root view for ZTB_TAX_GROUP'
define root view entity ZR_TAX_GROUP
  as select from ztb_tax_group
  composition [0..*] of ZI_TAX_CODE as _child
{
  key type                  as Type,
  key tax_group_id          as TaxGroupId,
      description           as Description,
      created_by            as CreatedBy,
      created_at            as CreatedAt,
      local_last_changed_by as LocalLastChangedBy,
      local_last_changed_at as LocalLastChangedAt,
      last_changed_at       as LastChangedAt,
      _child // Make association public
}
