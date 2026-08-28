@AbapCatalog.viewEnhancementCategory: [ #NONE ]

@AccessControl.authorizationCheck: #NOT_REQUIRED

@EndUserText.label: 'View Entity for ZTB_SERVICE_ATM'

@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: false

@ObjectModel.usageType: { serviceQuality: #X, sizeCategory: #S, dataClass: #MIXED }

define view entity zi_service_atm
  as select from ztb_service_atm

  association to parent ZR_SERVICE_DEF as _ServiceDef on $projection.ServiceName = _ServiceDef.ServiceName

{
  key ext                   as Ext,
  key service_name          as ServiceName,

      file_data             as FileData,
      mime_type             as MimeType,
      file_name             as FileName,
      file_content          as FileContent,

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
