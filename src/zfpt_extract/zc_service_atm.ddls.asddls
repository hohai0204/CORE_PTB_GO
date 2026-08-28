@AccessControl.authorizationCheck: #NOT_REQUIRED

@EndUserText.label: 'Service Attachment'

@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: false

define view entity ZC_SERVICE_ATM
  as projection on zi_service_atm

{
  key Ext,
  key ServiceName,
      @Semantics.largeObject: { mimeType: 'MimeType', 
                                  fileName: 'FileName',
                                  acceptableMimeTypes: ['*'], 
                                  contentDispositionPreference: #INLINE }
      FileData,
      FileName,
      @Semantics.mimeType: true
      MimeType,
      FileContent,
      CreatedBy,
      CreatedAt,
      LocalLastChangedBy,
      LocalLastChangedAt,
      LastChangedAt,
      /* Associations */
      _ServiceDef : redirected to parent ZC_SERVICE_DEF
}
