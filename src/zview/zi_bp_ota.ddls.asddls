@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'View Entity for BP OTA Profile'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZI_BP_OTA
  as select from    I_BillingDocumentPartnerBasic as BillingDocumentPartnerBasic
    left outer join I_BusinessPartner             as BusinessPartner     on BusinessPartner.BusinessPartner = BillingDocumentPartnerBasic.Customer
    left outer join I_Customer                    as Customer            on BillingDocumentPartnerBasic.Customer = Customer.Customer
    left outer join I_Address_2                   as Address_2           on BillingDocumentPartnerBasic.AddressID = Address_2.AddressID
    left outer join I_BusinessPartnerBank         as BusinessPartnerBank on BusinessPartnerBank.BusinessPartner = Customer.Customer
    left outer join I_AddressEmailAddress_2       as AddressEmailAddress on  AddressEmailAddress.AddressID                    = Address_2.AddressID
                                                                         and AddressEmailAddress.EmailAddressIsCurrentDefault is not initial
    left outer join I_CountryText                 as CountryText         on  CountryText.Country  = Address_2.Country
                                                                         and CountryText.Language = 'E'
{
  key BillingDocumentPartnerBasic.BillingDocument,
      BillingDocumentPartnerBasic.Customer,
      concat_with_space (
        concat_with_space (
            concat_with_space( Address_2.OrganizationName1, Address_2.OrganizationName2, 1 ) ,
                               Address_2.OrganizationName3, 1),
                               Address_2.OrganizationName4, 1) as Name,
      case when Address_2.Country = 'VN'
           then ', Việt Nam'
           else  concat_with_space( ',' ,CountryText.CountryName, 1)
           end                                                 as CountryName,
      case when  Address_2.StreetSuffixName2 is not initial
           then concat_with_space( ',' , Address_2.StreetSuffixName2, 1 )
           else Address_2.StreetSuffixName2
           end                                                 as Street5,
      case when Address_2.StreetSuffixName1 is not initial
           then concat_with_space( ',' , Address_2.StreetSuffixName1, 1 )
           else Address_2.StreetSuffixName1
           end                                                 as Street4,
      case when Address_2.StreetPrefixName2 is not initial
           then concat_with_space( ',' ,Address_2.StreetPrefixName2 , 1)
           else Address_2.StreetPrefixName2
           end                                                 as Street3,
      Address_2.StreetPrefixName1                              as Street2,
      Address_2.StreetName                                     as Street1,
      Address_2.HouseNumber                                    as AdressHouse,
      Customer.IsOneTimeAccount,
      Customer.TaxNumber1                                      as MST,
      Customer.FaxNumber                                       as Fax,
      Customer.TelephoneNumber1                                as Phone,
      BusinessPartnerBank.BankAccount                          as BusinessPartnerBankAccount,
      AddressEmailAddress.EmailAddress
}
where
      Customer.IsOneTimeAccount                   is not initial
  and BillingDocumentPartnerBasic.PartnerFunction = 'RE'
