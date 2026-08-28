@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'View entity for BP. Profile'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZI_BP
  as select from    I_BusinessPartner       as BP
    left outer join I_BusPartAddress        as BusPartAddress      on BP.BusinessPartner = BusPartAddress.BusinessPartner
    left outer join I_Address_2             as Address_2           on BusPartAddress.AddressID = Address_2.AddressID //                 left outer  join   I_BusinessPartnerAddress  as Address_2  on BusPartAddress.AddressID = Address_2 .AddressNumber
    left outer join I_Customer              as Customer            on BP.BusinessPartner = Customer.Customer
    left outer join I_Supplier              as Supplier            on BP.BusinessPartner = Supplier.Supplier
    left outer join I_BusinessPartnerBank   as BusinessPartnerBank on BusinessPartnerBank.BusinessPartner = Customer.Customer
    left outer join I_AddressEmailAddress_2 as AddressEmailAddress on  AddressEmailAddress.AddressID                    = Address_2.AddressID
                                                                   and AddressEmailAddress.EmailAddressIsCurrentDefault is not initial
    left outer join I_CountryText           as CountryText         on  CountryText.Country  = Address_2.Country
                                                                   and CountryText.Language = '쁩'
    left outer join I_CountryText           as CountryText_E       on  CountryText_E.Country  = Address_2.Country
                                                                   and CountryText_E.Language = 'E'
    left outer join I_AddressFaxNumber_2    as AddressFaxNumber    on  AddressFaxNumber.AddressID                = BusPartAddress.AddressID
                                                                   and AddressFaxNumber.AddressPersonID          = BP.PersonNumber
                                                                   and AddressFaxNumber.CommMediumSequenceNumber = '001'

{
  key BP.BusinessPartner,
      case when Customer.IsOneTimeAccount is not initial
             or Supplier.IsOneTimeAccount is not initial
           then concat_with_space (
                concat_with_space (
                concat_with_space ( BP.OrganizationBPName1, BP.OrganizationBPName2, 1),
                                    BP.OrganizationBPName3, 1), BP.OrganizationBPName4, 1 )
           else (
          case when BP.BusinessPartnerCategory = '1'
               then concat_with_space(BP.LastName, BP.FirstName, 1)
               when BP.BusinessPartnerCategory = '2'
               then (
               case when BP.OrganizationBPName2 is not initial
                     or  BP.OrganizationBPName3 is not initial
                     or  BP.OrganizationBPName4 is not initial
                    then concat_with_space (
                         concat_with_space( BP.OrganizationBPName2, BP.OrganizationBPName3, 1),
                                            BP.OrganizationBPName4, 1 )
                    else BP.OrganizationBPName1 end )
                    when BP.BusinessPartnerCategory = '3'
                    then concat_with_space( BP.GroupBusinessPartnerName1, BP.GroupBusinessPartnerName2, 1)
                    else ''
                    end
                    )
               end                                                         as Name,
      concat_with_space(
      concat_with_space(
      concat_with_space( BP.OrganizationBPName1, BP.OrganizationBPName2, 1),
                         BP.OrganizationBPName3, 1),
                         BP.OrganizationBPName4, 1 )                       as Name1234,
      case when Customer.IsOneTimeAccount is not initial
             or  Supplier.IsOneTimeAccount is not initial
           then concat_with_space( Address_2.StreetName, Address_2.CityName, 1 )
           else concat_with_space(
                  concat_with_space(
                  concat_with_space(
                  concat_with_space(
                  concat_with_space( Address_2.HouseNumber, Address_2.StreetName, 1),
                                     Address_2.StreetPrefixName1, 1 ),
                                     Address_2.StreetPrefixName2,  1),
                                     Address_2.StreetSuffixName1, 1 ),
                                     Address_2.StreetSuffixName2, 1)  end  as Address,

      case when Customer.IsOneTimeAccount is not initial
             or Supplier.IsOneTimeAccount is not initial
           then concat_with_space( Address_2.StreetName, Address_2.CityName, 1 )
           else concat_with_space(
                 concat_with_space(
                 concat_with_space(
                 concat_with_space(
                 concat_with_space( Address_2.HouseNumber, Address_2.StreetName, 1),
                                    Address_2.StreetPrefixName1, 1 ),
                                    Address_2.StreetPrefixName2,  1),
                                    Address_2.StreetSuffixName1, 1 ),
                                    Address_2.StreetSuffixName2, 1)  end   as Address_1,
      case when Address_2.Country = 'VN'
           then ', Việt Nam'
           else  concat_with_space( ',' ,CountryText_E.CountryName, 1) end as CountryName,
      Address_2.CityName,
      Address_2.PostalCode,
      case when  Address_2.StreetSuffixName2 is not initial
           then concat_with_space( ',' , Address_2.StreetSuffixName2, 1 )
           else Address_2.StreetSuffixName2 end                            as Street5,
      case when Address_2.StreetSuffixName1 is not initial
           then concat_with_space( ',' , Address_2.StreetSuffixName1, 1 )
           else Address_2.StreetSuffixName1 end                            as Street4,
      case when Address_2.StreetPrefixName2 is not initial
           then concat( ' ' ,Address_2.StreetPrefixName2 )
           else Address_2.StreetPrefixName2 end                            as Street3,
      //Address_2.StreetPrefixName2 as street3,
      Address_2.StreetPrefixName1                                          as Street2,
      Address_2.StreetName                                                 as Street1,
      Address_2.HouseNumber                                                as AdressHouse,
      case when Customer.IsOneTimeAccount is not initial
           then Customer.IsOneTimeAccount
           else Supplier.IsOneTimeAccount end                              as IsOneTimeAccount,
      case when Supplier.Supplier is not initial
           then Supplier.TaxNumber1
           else  Customer.TaxNumber1 end                                   as MST,
      case when Supplier.Supplier is not initial
           then Supplier.FaxNumber
           else Customer.FaxNumber end                                     as Fax,
      case when Supplier.Supplier is not initial
           then Supplier.PhoneNumber1
           else Customer.TelephoneNumber1 end                              as Phone,
      BusinessPartnerBank.BankAccount                                      as BankAccount,

      AddressEmailAddress.EmailAddress,
      BP.BusinessPartnerCategory                                           as BPCategory,
      BusinessPartnerBank.BankName,
      BusinessPartnerBank.BankNumber,
      BP.FormOfAddress,
      AddressFaxNumber._AddressCommunicationRemark.CommunicationRemarkText

}
