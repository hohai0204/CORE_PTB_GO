@Metadata.allowExtensions: true
@EndUserText.label: 'Service Definition'
@AccessControl.authorizationCheck: #CHECK
define root view entity ZC_SERVICE_DEF
  provider contract transactional_query
  as projection on ZR_SERVICE_DEF
{
  key ServiceName,
      ServiceDesc,
      RootNodeName,
      IsActiveDraft,
      TypeName,
      CreatedBy,
      CreatedAt,
      LocalLastChangedBy,
      LocalLastChangedAt,
      LastChangedAt,
      
      
      _ServiceAttachment : redirected to composition child ZC_SERVICE_ATM,
      _ServiceField      : redirected to composition child ZC_SERVICE_FLD,
      _ServiceForm      : redirected to composition child ZC_SERVICE_FORM

}
