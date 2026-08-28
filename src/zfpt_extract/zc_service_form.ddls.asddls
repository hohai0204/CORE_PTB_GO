@AccessControl.authorizationCheck: #NOT_REQUIRED

@EndUserText.label: 'Service Form - Sample Data'

@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: false
define view entity ZC_SERVICE_FORM
  as projection on ZI_SERVICE_FORM
{
  key Uuid,
  key ServiceName,
      @Semantics.largeObject: { mimeType: 'MimeType',
                                  fileName: 'FileName',
                                  acceptableMimeTypes: ['*'],
                                  contentDispositionPreference: #ATTACHMENT }
      FileData,
      FileName,
      @Semantics.mimeType: true
      MimeType,
      Note,
      CreatedBy,
      CreatedAt,
      LocalLastChangedBy,
      LocalLastChangedAt,
      LastChangedAt,
      /* Associations */
      _ServiceDef : redirected to parent ZC_SERVICE_DEF
}
