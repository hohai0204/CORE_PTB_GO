@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection View of ZI_COMPANY_N'
@Metadata.ignorePropagatedAnnotations: false
@Metadata.allowExtensions: true
define root view entity ZC_COMPANY_N
  provider contract transactional_query as projection on ZI_COMPANY_N
{
    key CompanyCode,
    AddressID,
    AddressPersonID,
    TenCtyVN,
    Diachi_VN,
    Mail,
    Web,
    MST,
    @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_VIRTUAL_COMPANY_N'
    virtual Phone : abap.char(255) 
}
