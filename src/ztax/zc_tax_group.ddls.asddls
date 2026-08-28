@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection view for ZR_TAX_GROUP'
@Metadata.allowExtensions: true
define root view entity ZC_TAX_GROUP
  provider contract transactional_query
  as projection on ZR_TAX_GROUP
{
  key Type,
  key TaxGroupId,
      Description,
      CreatedBy,
      CreatedAt,
      LocalLastChangedBy,
      LocalLastChangedAt,
      LastChangedAt,
      /* Associations */
      _child : redirected to composition child ZC_TAX_CODE
}
