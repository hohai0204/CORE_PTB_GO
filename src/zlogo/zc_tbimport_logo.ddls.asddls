@Metadata.allowExtensions: true
@EndUserText: {
  label: '###GENERATED Core Data Service Entity'
}
@ObjectModel: {
  sapObjectNodeType.name: 'ZTBIMPORT_LOGO'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_TBIMPORT_LOGO
  provider contract transactional_query
  as projection on ZR_TBIMPORT_LOGO
  association [1..1] to ZR_TBIMPORT_LOGO as _BaseEntity on $projection.Companycode = _BaseEntity.Companycode
{
  key Companycode,
  Attachment,
  Mimetype,
  Filename,
  @Semantics: {
    user.createdBy: true
  }
  CreatedBy,
  @Semantics: {
    systemDateTime.createdAt: true
  }
  CreatedAt,
  @Semantics: {
    user.localInstanceLastChangedBy: true
  }
  LocalLastChangedBy,
  @Semantics: {
    systemDateTime.localInstanceLastChangedAt: true
  }
  LocalLastChangedAt,
  @Semantics: {
    systemDateTime.lastChangedAt: true
  }
  LastChangedAt,
  _BaseEntity
}
