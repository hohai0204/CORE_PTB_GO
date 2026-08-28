@AccessControl.authorizationCheck: #CHECK
@Metadata.allowExtensions: true
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZR_ADS_FORM
  as select from ztb_ads_form as Form
  composition [1..*] of ZI_ADS_TEMPLATE as Template
{
  key form_name              as FormName,
      description            as Description,
      note                   as Note,
      creation_date          as CreationDate,
      last_modification_date as LastModificationDate,
      managed_by             as ManagedBy,
      tcode                  as Tcode,
      tcode_desc             as TcodeDesc,
      @Semantics.user.createdBy: true
      created_by             as CreatedBy,
      @Semantics.systemDateTime.createdAt: true
      created_at             as CreatedAt,
      @Semantics.user.localInstanceLastChangedBy: true
      local_last_changed_by  as LocalLastChangedBy,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      local_last_changed_at  as LocalLastChangedAt,
      @Semantics.systemDateTime.lastChangedAt: true
      last_changed_at        as LastChangedAt,

      Template

}
