@AbapCatalog.viewEnhancementCategory: [ #NONE ]

@AccessControl.authorizationCheck: #NOT_REQUIRED

@EndUserText.label: 'View entity for Attachment with Param'

@Metadata.ignorePropagatedAnnotations: true

@ObjectModel.usageType: { serviceQuality: #X, sizeCategory: #S, dataClass: #MIXED }

define view entity ZI_ATTACHMENT
  with parameters
    p_module_obj : zde_module_object,
    p_app_id     : zde_app_id

  as select from ZR_ATTACHMENT

  association [1..*] to ZI_ATTACHMENT_I as _AttachmentItem
    on  _AttachmentItem.AttachmentId = $projection.AttachmentId
    and _AttachmentItem.ModuleObject = $projection.ModuleObject
    and _AttachmentItem.AppId        = $projection.AppID

{
  key UUID                        as AttachmentId,
  key ModuleObject,
  key AppID,
  key _AttachmentItem.DocumentId,

      Attachment,
      Filename,
      Mimetype,
      Note,
      CreatedBy,
      CreatedAt,
      LocalLastChangedBy,
      LocalLastChangedAt,
      LastChangedAt,

      /* Associations */
      _AttachmentItem
}

where ModuleObject = $parameters.p_module_obj
  and AppID        = $parameters.p_app_id
