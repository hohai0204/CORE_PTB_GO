@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection view for ZI_EX_TMPL_ITM'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZC_EX_TMPL_ITM
  as projection on ZI_EX_TMPL_ITM
{
  key TemplateId,
  key FieldPosition,
      ExcelColumn,
      FieldName,
      FieldLabel,
      FieldType,
      Createdby,
      Createdat,
      Locallastchangedby,
      Locallastchangedat,
      Lastchangedat,
      /* Associations */
      _TemplateHeader : redirected to parent ZC_EX_TMPL_HDR
}
