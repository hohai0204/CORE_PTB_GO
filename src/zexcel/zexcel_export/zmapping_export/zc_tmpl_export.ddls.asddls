@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define  view entity ZC_TMPL_EXPORT
 as projection on ZR_TMPL_EXPORT
{
  key Report_Name,
  key uuid,
  key template,
  key Row_Num,
  key Col_Num,
  Value,
  Style,
  MergeNgang,
  MergeDoc,
  LevelNum,
  bgcolor,
  fontcolor,
      layout,
  itemname,
  levelname  ,
  zlevelvalue,
  FileLocation,
  Width,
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
    /* Associations */
   _root : redirected to parent ZC_UPLOAD_TMPL
}
