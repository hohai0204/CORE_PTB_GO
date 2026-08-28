@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@ObjectModel.sapObjectNodeType.name: 'ZTBTEMPLATE_EXL'

define  view entity ZR_TMPL_EXPORT
  as select from ztb_tmpl_export
    association to parent  ZR_UPLOAD_TMPL as _root on $projection.Uuid = _root.Uuid
{
  key report_name as Report_Name,
  key uuid as Uuid,
  key template,
  key row_num as Row_Num,
  key col_num as Col_Num,
  value as Value,
  style as Style,
  merge_ngang as MergeNgang,
  merge_doc as MergeDoc,
  level_num as LevelNum,
  bg_color as bgcolor,
  font_color as fontcolor,
      layout  as layout,
  itemname,
  levelname  ,
  zlevelvalue,
  file_location as FileLocation,
  width as Width,
 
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
          _root
}
