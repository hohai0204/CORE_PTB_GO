@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection view for ZI_TAX_CODE'
@Metadata.allowExtensions: true
define view entity ZC_TAX_CODE as projection on ZI_TAX_CODE
{
    key Type,
    key TaxGroupId,
    key TaxCode,
    CreatedBy,
    CreatedAt,
    LocalLastChangedBy,
    LocalLastChangedAt,
    LastChangedAt,
    /* Associations */
    _root: redirected to parent ZC_TAX_GROUP
}
