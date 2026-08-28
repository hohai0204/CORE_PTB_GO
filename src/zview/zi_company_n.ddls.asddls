@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'View Entity Companycode'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
/*+[hideWarning] { "IDS" : [ "CARDINALITY_CHECK" ]  }  */
define root view entity ZI_COMPANY_N
  as select from I_CompanyCode as Company
  association [1..1] to I_Address_2             as _Address             on _Address.AddressID = $projection.AddressID
  association [1..1] to I_AddressMainWebsiteURL as _MainWebsiteURL      on _MainWebsiteURL.AddressID = $projection.AddressID
    association [1..1] to I_AddressPhoneNumber_2  as _AddressPhoneNumber  on _AddressPhoneNumber.AddressID = $projection.AddressID
  association [1..1] to I_AddressEmailAddress_2 as _AddressEmailAddress on _AddressEmailAddress.AddressID = $projection.AddressID
{


  key  Company.CompanyCode,
       Company.AddressID,
       _Address.AddressPersonID,
       concat_with_space( _Address.OrganizationName1, _Address.OrganizationName2, 1 )                                                                                   as TenCtyVN,
       //       concat_with_space( _Address.OrganizationName1, concat_with_space(_Address.OrganizationName2, _Address.OrganizationName3, 1 ), 1 )                                as TenCtyVN,
       concat_with_space( _Address.OrganizationName3, _Address.OrganizationName4, 1 )                                                                                   as TenCtyEN,
       concat_with_space( _Address.StreetName ,
            concat_with_space( _Address.StreetPrefixName1 ,
            concat_with_space( _Address.CityName, _Address.Country, 1  ) , 1 )  , 1 )                                                                                   as Diachi,


       concat_with_space( concat( _Address.StreetName, ',' ),
            concat_with_space( concat( _Address.StreetPrefixName1, ',' ),
                                _Address.CityName , 1 ), 1 )                                                                                                            as Diachi2,
       case when Company.Country = 'VN' then concat(
                                                 concat_with_space(
                                                       concat_with_space (
                                                           concat_with_space(
                                                                 concat_with_space( _Address.StreetPrefixName1 , _Address.StreetPrefixName2 , 1 ) , _Address.StreetName, 1 ), _Address.DistrictName, 1 ),  _Address.CityName , 1 ) ,   ', Việt Nam' )

                                   else concat( concat( _Address.StreetSuffixName1 , _Address.StreetSuffixName2 ) , _Address.CityName ) end                             as Diachi_VN,

       concat(  _Address.StreetSuffixName1 , concat_with_space( ',', concat( _Address.StreetSuffixName2 , concat_with_space( ',' , _Address.VillageName , 1 ) ) , 1 ) ) as DiaChiEN,



       _AddressEmailAddress.EmailAddress                                                                                                                                as Mail,
       _MainWebsiteURL.UniformResourceIdentifier                                                                                                                        as Web,
              _AddressPhoneNumber.InternationalPhoneNumber                                                                                                                     as Phone,
       Company.VATRegistration                                                                                                                                          as MST

       //  AddressPhoneNumber.PhoneAreaCodeSubscriberNumber,
       //  AddressPhoneNumber.PhoneNumberCountry

}
