@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: '###GENERATED Core Data Service Entity'
}
@ObjectModel: {
  sapObjectNodeType.name: 'ZEXCEL_UP_TMPL'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_EX_TMPL_HDR
  provider contract transactional_query
  as projection on ZR_EX_TMPL_HDR
  association [1..1] to ZR_EX_TMPL_HDR as _BaseEntity on $projection.TemplateID = _BaseEntity.TemplateID
{
  key TemplateID,
      Description,
      @Consumption.valueHelpDefinition: [{ entity: { name: 'ZI_CDS_VIEWS_VH', element: 'EntityName' } }]
      TargetCdsView,
      SheetName,
      @Semantics: {
        user.createdBy: true
      }
      CreatedBy,
      @Semantics: {
        systemDateTime.createdAt: true
      }
      CreatedAt,
      @Semantics: {
        user.localInstanceLastChangedBy: true
      }
      LocalLastChangedBy,
      @Semantics: {
        systemDateTime.localInstanceLastChangedAt: true
      }
      LocalLastChangedAt,
      @Semantics: {
        systemDateTime.lastChangedAt: true
      }
      LastChangedAt,
      _BaseEntity,
      _TemplateItems : redirected to composition child ZC_EX_TMPL_ITM
}
