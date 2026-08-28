@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS View for Company Profile'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZCDS_COMPANY
  as select from    I_CompanyCode           as t001
    left outer join I_Address_2             as adrc           on adrc.AddressID = t001.AddressID
    left outer join I_AddressMainWebsiteURL as MainWebsiteURL on MainWebsiteURL.AddressID = adrc.AddressID
    left outer join I_AddressPhoneNumber_2  as PhoneNumber    on PhoneNumber.AddressID = adrc.AddressID
    left outer join I_AddressEmailAddress_2 as Email          on Email.AddressID = adrc.AddressID
    left outer join I_AddressFaxNumber_2    as faxNumber      on  faxNumber.AddressID       = adrc.AddressID
                                                              and faxNumber.AddressPersonID = adrc.AddressPersonID
  // left outer join ZCDS_COMPANY_RAW as address_raw on t001.CompanyCode = address_raw.CompanyCode
{
  t001.CompanyCode                                                                                                                                       as bwkey,
  t001.CompanyCode,
  concat_with_space( adrc.OrganizationName1, adrc.OrganizationName2, 1 )                                                                                 as tencty_vn,
  adrc.OrganizationName4                                                                                                                                 as tencty_en,
  case when t001.Country = 'VN' then concat(
                                            concat_with_space(
                                                  concat_with_space (
                                                      concat_with_space(
                                                            concat_with_space( adrc.StreetPrefixName1 , adrc.StreetPrefixName2 , 1 ) , adrc.StreetName, 1 ), adrc.DistrictName, 1 ),  adrc.CityName , 1 ) ,   ', Việt Nam' )

                              else concat( concat( adrc.StreetSuffixName1 , adrc.StreetSuffixName2 ) , adrc.CityName ) end                               as diachi_vn,
  case when t001.Country = 'VN' then concat(

              concat_with_space(
                              concat_with_space( adrc.StreetPrefixName1 , adrc.StreetPrefixName2 , 1 ) ,  adrc.CityName , 1 ) ,   ', Việt Nam' )

  else concat( concat( adrc.StreetSuffixName1 , adrc.StreetSuffixName2 ) , adrc.CityName ) end                                                           as diachi_vn23,

  concat_with_space( adrc.StreetSuffixName1, concat_with_space( adrc.StreetSuffixName2, concat_with_space( adrc.CityName, adrc.Country , 1 ) , 1 ) , 1 ) as diachi_en,
  concat_with_space( adrc.StreetSuffixName1, concat_with_space( adrc.StreetSuffixName2,  adrc.VillageName, 1 ) , 1 )                                     as diachi_zsd06,
  adrc.AddressID,
  adrc.AddressPersonID,
  Email.EmailAddress                                                                                                                                     as mail,
  MainWebsiteURL.UniformResourceIdentifier                                                                                                               as web,
  PhoneNumber.InternationalPhoneNumber                                                                                                                   as Phone,
  t001.VATRegistration                                                                                                                                   as mst,

  PhoneNumber.PhoneAreaCodeSubscriberNumber,
  PhoneNumber.PhoneNumberCountry,
  faxNumber.FaxAreaCodeSubscriberNumber                                                                                                                  as Fax,
  adrc.OrganizationName3,
  adrc.OrganizationName4



}
