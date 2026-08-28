@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection View for ZI_ADS_TEMPLATE'
@Metadata.ignorePropagatedAnnotations: false
@Metadata.allowExtensions: true
define view entity ZC_ADS_TEMPLATE
  as projection on ZI_ADS_TEMPLATE
{
  key TemplateName,
  key VersionNumber,
  key Language,
  key FormName,
      @EndUserText.label: 'Description'
      Description,

      @EndUserText.label: 'Note'
      Note,
      @EndUserText.label: 'Locale'
      Locale,
      @EndUserText.label: 'Creation Date'
      CreationDate,
      @EndUserText.label: 'Managed By'
      ManagedBy,
      @EndUserText.label: 'Version Object ID'
      VersionObjectId,

      @EndUserText.label: 'Is Latest Version'
      IsLatestVersion,
      @EndUserText.label: 'Last Modification Date'
      LastModificationDate,
      CreatedBy,
      CreatedAt,
      LocalLastChangedBy,
      LocalLastChangedAt,
      LastChangedAt,
      /* Associations */

      Form : redirected to parent ZC_ADS_FORM
}
