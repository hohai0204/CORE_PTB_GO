@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Attachment Item'
@Metadata.ignorePropagatedAnnotations: false
@Metadata.allowExtensions: true
define view entity ZC_ATTACHMENT_I
  as projection on ZI_ATTACHMENT_I

{
  key AttachmentId,
  key ModuleObject,
  key AppId,
  key DocumentId,
      Note,
      CreatedBy,
      CreatedAt,
      LocalLastChangedBy,
      LocalLastChangedAt,
      LastChangedAt,

      _Attachment : redirected to parent ZC_ATTACHMENT
}
