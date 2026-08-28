@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'View Entity for Company Raw'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZI_COMPANY_RAW
  as select from    I_CompanyCode as Company
    left outer join I_Address_2   as Address on Address.AddressID = Company.AddressID
{
  Company.CompanyCode                                                      as BWKEY,
  Company.CompanyCode,
  Company.Country,
  case when Company.Country <> 'VN'
       then concat(
            concat( Address.StreetSuffixName1 , Address.StreetSuffixName2 ),
            Address.CityName )
       else ''
       end                                                                 as DiaChiVN,
  // Từng phần address
  case when Address.StreetPrefixName1 is not null
       then Address.StreetPrefixName1
       else ''
       end                                                                 as Addr1,
  case when Address.StreetPrefixName2 is not null
      then concat('r ', Address.StreetPrefixName2)
      else ''
      end                                                                  as Addr2,
  case when Address.StreetName       is not null
       then concat('r ', Address.StreetName)
       else ''
       end                                                                 as Addr3,
  case when Address.DistrictName     is not null
       then concat(', ', Address.DistrictName)
       else ''
       end                                                                 as Addr4,
  case when Address.CityName         is not null
       then concat(', ', Address.CityName)
       else ''
       end                                                                 as Addr5,

  concat_with_space( Address.StreetSuffixName1,
    concat_with_space( Address.StreetSuffixName2,
    concat_with_space( Address.CityName, Address.Country , 1 ) , 1 ) , 1 ) as DiaChiEN

}
