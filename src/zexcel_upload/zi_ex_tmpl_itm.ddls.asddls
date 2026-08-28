@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'View entity for ZTB_EX_TMPL_ITM'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZI_EX_TMPL_ITM
  as select from ztb_ex_tmpl_itm
  association to parent ZR_EX_TMPL_HDR as _TemplateHeader on $projection.TemplateId = _TemplateHeader.TemplateID
{
  key template_id        as TemplateId,
  key field_position     as FieldPosition,
      excel_column       as ExcelColumn,
      field_name         as FieldName,
      field_label        as FieldLabel,
      field_type         as FieldType,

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
      _TemplateHeader
}
