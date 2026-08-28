@AccessControl.authorizationCheck: #CHECK
@Metadata.allowExtensions: true
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZR_SERVICE_DEF
  as select from ztb_service_def as Service
  composition [0..*] of zi_service_atm  as _ServiceAttachment
  composition [0..*] of zi_service_fld  as _ServiceField
  composition [0..*] of ZI_SERVICE_FORM as _ServiceForm
{
  key service_name          as ServiceName,
      service_desc          as ServiceDesc,
      root_node_name        as RootNodeName,
      is_active_draft       as IsActiveDraft,
      type_name             as TypeName,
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
      _ServiceAttachment,
      _ServiceField,
      _ServiceForm

}
