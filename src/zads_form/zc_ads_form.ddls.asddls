@Metadata.allowExtensions: true
@EndUserText.label: '###GENERATED Core Data Service Entity'
@AccessControl.authorizationCheck: #CHECK
define root view entity ZC_ADS_FORM
  provider contract transactional_query
  as projection on ZR_ADS_FORM
{
  key FormName,
  Description,
  Note,
  CreationDate,
  LastModificationDate,
  ManagedBy,
  Tcode,
  TcodeDesc,
  CreatedBy,
  CreatedAt,
  LocalLastChangedBy,
  LocalLastChangedAt,
  LastChangedAt,
      Template      : redirected to composition child ZC_ADS_TEMPLATE
  
}
