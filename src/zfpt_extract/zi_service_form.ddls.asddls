@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'View entity for ZTB_SERVICE_FORM'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZI_SERVICE_FORM
  as select from ztb_service_form
  association to parent ZR_SERVICE_DEF as _ServiceDef on $projection.ServiceName = _ServiceDef.ServiceName
{
  key uuid                  as Uuid,
  key service_name          as ServiceName,
      file_name             as FileName,
      mime_type             as MimeType,
      file_data             as FileData,
      note                  as Note,

      @Semantics.user.createdBy: true
      created_by            as CreatedBy,

      @Semantics.systemDateTime.createdAt: true
      created_at            as CreatedAt,

      @Semantics.user.localInstanceLastChangedBy: true
      local_last_changed_by as LocalLastChangedBy,

      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      local_last_changed_at as LocalLastChangedAt,

      @Semantics.systemDateTime.lastChangedAt: true
      last_changed_at       as LastChangedAt,
      
      _ServiceDef
}
