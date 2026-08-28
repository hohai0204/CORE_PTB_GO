@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'View Entity for Plant Profile'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZI_Plant
  as select from    I_Plant                 as Plant
    left outer join I_Address_2             as Address        on Address.AddressID = Plant.AddressID
    left outer join I_AddressMainWebsiteURL as MainWebsiteURL on MainWebsiteURL.AddressID = Address.AddressID
    left outer join I_AddressPhoneNumber_2  as PhoneNumber    on PhoneNumber.AddressID = Address.AddressID
{
  key Plant.Plant,
      Plant.PlantName,
      Plant.AddressID,
      Plant.ValuationArea,
      concat_with_space(
        concat_with_space( Address.OrganizationName1 , Address.OrganizationName2 , 1 ),
                           Address.OrganizationName3, 1 )  as Ten,
      concat_with_space(
        concat_with_space(
         concat_with_space(
          concat_with_space(
           concat_with_space(
            concat_with_space( Address.HouseNumber, Address.Street, 1 ), Address.StreetPrefixName1, 1
                                                    ), Address.StreetPrefixName2, 1
                                             ), Address.StreetSuffixName1, 1
                                      ), Address.StreetSuffixName2, 1
                               ), Address.CityName , 1
                       )                                   as DiaChi,
      MainWebsiteURL.UniformResourceIdentifier             as Web,
      PhoneNumber.PhoneNumberCountry                       as Phone,
      Address.OrganizationName4                            as NameEN,
      concat_with_space(
       concat_with_space( Address.StreetName, Address.VillageName, 1 ),
                          Address.CityName , 1
                       )                                   as Address,
      concat_with_space( Address.StreetPrefixName1,
      $projection.Address, 1 )                             as FullAddress,
      Address.StreetName,
      Address.VillageName,
      Address.CityName,
      Address._Country._Text[ Language = '쁩' ].CountryName as Country,
      Address.PostalCode,
      Address.StreetPrefixName2
}
