@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Upload Template file excel'
@Metadata.allowExtensions: true
define root view entity ZC_UPLOAD_TMPL provider contract transactional_query
  as projection on ZR_UPLOAD_TMPL
{
    key Uuid,
    Report_Name,
    template,
    Version,
    Status,
    Attachment,
    Mimetype,
    Filename,
    CreatedBy,
    CreatedAt,
    LocalLastChangedBy,
    LocalLastChangedAt,
    LastChangedAt,
    /* Associations */
    _OverallStatus,
    _dataFile   : redirected to composition child ZC_TMPL_EXPORT
}
