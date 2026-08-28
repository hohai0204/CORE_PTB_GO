@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'View entity for ZTB_ADS_TEMPLATE'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZI_ADS_TEMPLATE
  as select from ztb_ads_template as Template

  association to parent ZR_ADS_FORM as Form on $projection.FormName = Form.FormName
{
  key template_name          as TemplateName,
  key version_number         as VersionNumber,
  key language               as Language,
  key form_name              as FormName,
      description            as Description,
      note                   as Note,
      locale                 as Locale,
      creation_date          as CreationDate,
      managed_by             as ManagedBy,
      version_object_id      as VersionObjectId,
      is_latest_version      as IsLatestVersion,
      last_modification_date as LastModificationDate,
      created_by             as CreatedBy,
      created_at             as CreatedAt,
      local_last_changed_by  as LocalLastChangedBy,
      local_last_changed_at  as LocalLastChangedAt,
      last_changed_at        as LastChangedAt,

      Form
}

