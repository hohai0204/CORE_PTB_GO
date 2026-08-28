@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection view for ZI_SERVICE_FLD'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZC_SERVICE_FLD
  as projection on zi_service_fld
{
  key FieldName,
  key ServiceName,
      Value,
      CreatedBy,
      CreatedAt,
      LocalLastChangedBy,
      LocalLastChangedAt,
      LastChangedAt,
      /* Associations */
      _ServiceDef : redirected to parent ZC_SERVICE_DEF
}
