@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Upload Template Excel Export'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZR_UPLOAD_TMPL as select from  ztb_upload_tmpl as _File
    composition [1..*] of ZR_TMPL_EXPORT as _dataFile
  association [0..1] to ZI_STATUS_UP_TMPL_VH         as _OverallStatus on  $projection.Status      = _OverallStatus.Status
                                                                and _OverallStatus.language = $session.system_language
{
  key uuid                  as Uuid,
      report_name as Report_Name,
      template,
      zver as Version,
      status                as Status,
      @Semantics.largeObject: { mimeType: 'Mimetype',
                                fileName: 'Filename',
                                contentDispositionPreference: #INLINE }
      attachment            as Attachment,
      @Semantics.mimeType: true
      mimetype              as Mimetype,
      filename              as Filename,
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
      _OverallStatus,
         _dataFile

}
