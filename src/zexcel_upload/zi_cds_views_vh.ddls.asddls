@EndUserText.label: 'Value help CDS Views'
@Metadata.allowExtensions: true
@Search.searchable: true
@ObjectModel.query.implementedBy: 'ABAP:ZCL_CE_CDS_VH'
define custom entity ZI_CDS_VIEWS_VH
{
      @UI.lineItem: [{ position: 10, label: 'CDS View Name' }]
      @UI.selectionField: [{ position: 10 }]
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
  key EntityName  : abap.char(50);
  
      @UI.lineItem: [{ position: 20, label: 'Development Package' }]
      @UI.selectionField: [{ position: 20 }]
      @Search.defaultSearchElement: true
      DevelopmentPackage : abap.char(100);

}
