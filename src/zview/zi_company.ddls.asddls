@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'View Entity for Company Profile'
@Metadata.ignorePropagatedAnnotations: false
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}

define view entity ZI_COMPANY
  as select from    I_CompanyCode           as Company
    left outer join I_Address_2             as Address             on Address.AddressID = Company.AddressID
    left outer join I_AddressMainWebsiteURL as MainWebsiteURL      on MainWebsiteURL.AddressID = Address.AddressID
    left outer join I_AddressPhoneNumber_2  as AddressPhoneNumber  on AddressPhoneNumber.AddressID = Address.AddressID
    left outer join I_AddressEmailAddress_2 as AddressEmailAddress on AddressEmailAddress.AddressID = Address.AddressID
    left outer join ZI_COMPANY_RAW          as Raw                 on Company.CompanyCode = Raw.CompanyCode
{
  Company.CompanyCode                                                             as BWKEY,
  Company.CompanyCode,
  concat_with_space( Address.OrganizationName1, Address.OrganizationName2, 1 )    as TenCtyVN,
  Address.OrganizationName4                                                       as TenCtyEN,
  case when Company.Country = 'VN'
       then concat(
             concat_with_space(
             concat_with_space(
             concat_with_space(
             concat_with_space( Address.StreetPrefixName1 , Address.StreetPrefixName2 , 1 ) ,
                                Address.StreetName, 1 ), Address.DistrictName, 1 ),
                                Address.CityName , 1 ) ,   ', Việt Nam' )
        else concat(
             concat( Address.StreetSuffixName1 , Address.StreetSuffixName2 ),
                     Address.CityName )
        end                                                                       as DiaChiVN,

  concat_with_space( Address.StreetSuffixName1,
    concat_with_space( Address.StreetSuffixName2,
    concat_with_space( Address.CityName, Address.Country , 1 ) , 1 ) , 1 )        as DiaChiEN,
  concat_with_space( Address.StreetSuffixName1,
    concat_with_space( Address.StreetSuffixName2,  Address.VillageName, 1 ) , 1 ) as DiaChiZSD06,
  Address.AddressID,
  Address.AddressPersonID,
  AddressEmailAddress.EmailAddress                                                as Mail,
  MainWebsiteURL.UniformResourceIdentifier                                        as Web,
  AddressPhoneNumber.InternationalPhoneNumber                                     as Phone,
  Company.VATRegistration                                                         as MST,

  AddressPhoneNumber.PhoneAreaCodeSubscriberNumber,
  AddressPhoneNumber.PhoneNumberCountry

}
