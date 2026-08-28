@Metadata.allowExtensions: true
@EndUserText: {
  label: 'Attachment'
}
@ObjectModel: {
  sapObjectNodeType.name: 'ZATTACHMENT'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_ATTACHMENT
  provider contract transactional_query
  as projection on ZR_ATTACHMENT
  association [1..1] to ZR_ATTACHMENT as _BaseEntity on $projection.UUID = _BaseEntity.UUID
{
  key UUID,
      ModuleObject,
      AppID,

      @Semantics.largeObject: {
        fileName: 'Filename',
        mimeType: 'Mimetype',
        contentDispositionPreference: #INLINE,
        acceptableMimeTypes: [ '*' ]
      }
      Attachment,
      Filename,
      @Semantics.mimeType: true
      Mimetype,
      
      Note,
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
      
      _BaseEntity,
      
      _AttachmentItem : redirected to composition child ZC_ATTACHMENT_I
}
