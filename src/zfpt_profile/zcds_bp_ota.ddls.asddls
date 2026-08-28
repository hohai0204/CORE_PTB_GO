@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS View Business Partner OTA'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZCDS_BP_OTA
  as select from    I_BillingDocumentPartnerBasic as bill_partner
    left outer join I_BusinessPartner             as but000  on but000.BusinessPartner = bill_partner.Customer
    left outer join I_Customer                    as kna1    on bill_partner.Customer = kna1.Customer
    left outer join I_Address_2                   as adrc    on bill_partner.AddressID = adrc.AddressID
    left outer join I_BusinessPartnerBank         as bank    on bank.BusinessPartner = kna1.Customer
    left outer join I_AddressEmailAddress_2       as email   on  email.AddressID                    = adrc.AddressID
                                                             and email.EmailAddressIsCurrentDefault is not initial
    left outer join I_CountryText                 as t005t_E on  t005t_E.Country  = adrc.Country
                                                             and t005t_E.Language = 'E'
{

  key bill_partner.BillingDocument,
      bill_partner.Customer,
      concat_with_space ( concat_with_space (
               concat_with_space( adrc.OrganizationName1, adrc.OrganizationName2, 1 ) , adrc.OrganizationName3, 1), adrc.OrganizationName4, 1)   as name,
      case when adrc.Country = 'VN' then ', Việt Nam' else  concat_with_space( ',' ,t005t_E.CountryName, 1) end                                  as CountryName,
      case when  adrc.StreetSuffixName2 is not initial then concat_with_space( ',' , adrc.StreetSuffixName2, 1 ) else adrc.StreetSuffixName2 end as street5,
      case when adrc.StreetSuffixName1 is not initial then concat_with_space( ',' , adrc.StreetSuffixName1, 1 ) else adrc.StreetSuffixName1 end  as street4,
      case when adrc.StreetPrefixName2 is not initial then concat_with_space( ',' ,adrc.StreetPrefixName2 , 1) else adrc.StreetPrefixName2 end   as street3,
      adrc.StreetPrefixName1                                                                                                                     as street2,
      adrc.StreetName                                                                                                                            as street1,
      adrc.HouseNumber                                                                                                                           as adress_house,
      kna1.IsOneTimeAccount,
      kna1.TaxNumber1                                                                                                                            as MST,
      kna1.FaxNumber                                                                                                                             as Fax,
      kna1.TelephoneNumber1                                                                                                                      as Phone,
      bank.BankAccount                                                                                                                           as BankAccount,
      email.EmailAddress


}
where
      kna1.IsOneTimeAccount        is not initial
  and bill_partner.PartnerFunction = 'RE'
