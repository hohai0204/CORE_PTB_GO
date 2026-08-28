@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZEXCEL_UP_TMPL'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZR_EX_TMPL_HDR
  as select from ztb_ex_tmpl_hdr as TemplateHeader
  composition [0..*] of ZI_EX_TMPL_ITM as _TemplateItems
{
  key template_id           as TemplateID,
      description           as Description,
      target_cds_view       as TargetCdsView,
      sheet_name            as SheetName,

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

      _TemplateItems
}
