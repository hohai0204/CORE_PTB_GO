@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Business partner Detail'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZCDS_BP
  as select from    I_BusinessPartner       as but000
    left outer join I_BusPartAddress        as but020   on but000.BusinessPartner = but020.BusinessPartner
    left outer join I_Address_2             as adrc     on but020.AddressID = adrc.AddressID
  //                 left outer  join   I_BusinessPartnerAddress  as adrc on but020.AddressID = adrc.AddressNumber
    left outer join I_Customer              as kna1     on but000.BusinessPartner = kna1.Customer
    left outer join I_Supplier              as supplier on but000.BusinessPartner = supplier.Supplier
    left outer join I_BusinessPartnerBank   as bank     on bank.BusinessPartner = kna1.Customer
    left outer join I_AddressEmailAddress_2 as email    on  email.AddressID                    = adrc.AddressID
                                                        and email.EmailAddressIsCurrentDefault is not initial
    left outer join I_CountryText           as t005t    on  t005t.Country  = adrc.Country
                                                        and t005t.Language = '쁩'
    left outer join I_CountryText           as t005t_E  on  t005t_E.Country  = adrc.Country
                                                        and t005t_E.Language = 'E'
    left outer join I_AddressFaxNumber_2    as Fax      on  Fax.AddressID                = but020.AddressID
                                                        and Fax.AddressPersonID          = but000.PersonNumber
                                                        and Fax.CommMediumSequenceNumber = '001'
{
  key but000.BusinessPartner,
      case when kna1.IsOneTimeAccount is not initial or  supplier.IsOneTimeAccount is not initial then  concat_with_space ( concat_with_space (
               concat_with_space( adrc.OrganizationName1, adrc.OrganizationName2, 1 ) , adrc.OrganizationName3, 1), adrc.OrganizationName4, 1)

           else (
                   case when but000.BusinessPartnerCategory = '1' then concat_with_space(but000.LastName, but000.FirstName, 1)
                        when but000.BusinessPartnerCategory = '2' then (
                                                        case when but000.OrganizationBPName2 is not initial or
                                                                  but000.OrganizationBPName3 is not initial or
                                                                  but000.OrganizationBPName4 is not initial
                                                                  then concat_with_space (
                                                                              concat_with_space( but000.OrganizationBPName2, but000.OrganizationBPName3, 1), but000.OrganizationBPName4, 1
                                                                                          )
                                                             else but000.OrganizationBPName1 end
                                                     )
                        when but000.BusinessPartnerCategory = '3' then concat_with_space( but000.GroupBusinessPartnerName1, but000.GroupBusinessPartnerName2, 1)  end

                 )

                                                                  end                                                                                                                      as name,
      //      concat_with_space ( concat_with_space ( concat_with_space( but000.OrganizationBPName1, but000.OrganizationBPName2,1 ), but000.OrganizationBPName3, 1), but000.OrganizationBPName4, 1 )       as name1234,
      concat_with_space( concat_with_space( concat_with_space( but000.OrganizationBPName1, but000.OrganizationBPName2, 1), but000.OrganizationBPName3, 1), but000.OrganizationBPName4, 1 ) as name1234,
      concat_with_space( concat_with_space(  but000.OrganizationBPName2, but000.OrganizationBPName3, 1), but000.OrganizationBPName4, 1 )                                                   as name234,
      but000.OrganizationBPName1                                                                                                                                                           as name1,
      case when kna1.IsOneTimeAccount is not initial or  supplier.IsOneTimeAccount is not initial  then concat_with_space( adrc.StreetName, adrc.CityName, 1 )
           else         concat_with_space(
                          concat_with_space(
                            concat_with_space(
                              concat_with_space(
                                 concat_with_space( adrc.HouseNumber, adrc.StreetName, 1), adrc.StreetPrefixName1, 1 ),
                                                     adrc.StreetPrefixName2,  1),
                                                     adrc.StreetSuffixName1, 1 ),
                                                     adrc.StreetSuffixName2, 1)  end                                                                                                       as address,

      case when kna1.IsOneTimeAccount is not initial or  supplier.IsOneTimeAccount is not initial  then concat_with_space( adrc.StreetName, adrc.CityName, 1 )
                else         concat_with_space(
                               concat_with_space(
                                 concat_with_space(
                                   concat_with_space(
                                      concat_with_space( adrc.HouseNumber, adrc.StreetName, 1), adrc.StreetPrefixName1, 1 ),
                                                          adrc.StreetPrefixName2,  1),
                                                          adrc.StreetSuffixName1, 1 ),
                                                          adrc.StreetSuffixName2, 1)  end                                                                                                  as address_fi,
      case when kna1.IsOneTimeAccount is not initial or  supplier.IsOneTimeAccount is not initial  then concat_with_space( adrc.StreetName, adrc.CityName, 1 )
        else         concat_with_space(
                       concat_with_space(
                         concat_with_space(
                           concat_with_space(
                              concat_with_space( adrc.HouseNumber, adrc.StreetName, 1), adrc.StreetPrefixName1, 1 ),
                                                  adrc.StreetPrefixName2,  1),
                                                  adrc.StreetSuffixName1, 1 ),
                                                  adrc.StreetSuffixName2, 1)  end                                                                                                          as address_1,
      case when adrc.Country = 'VN' then ', Việt Nam' else  concat_with_space( ',' ,t005t_E.CountryName, 1) end                                                                            as CountryName,
      adrc.CityName,
      adrc.PostalCode,
      case when  adrc.StreetSuffixName2 is not initial then concat_with_space( ',' , adrc.StreetSuffixName2, 1 ) else adrc.StreetSuffixName2 end                                           as street5,
      case when adrc.StreetSuffixName1 is not initial then concat_with_space( ',' , adrc.StreetSuffixName1, 1 ) else adrc.StreetSuffixName1 end                                            as street4,
      case when adrc.StreetPrefixName2 is not initial then concat( ' ' ,adrc.StreetPrefixName2 ) else adrc.StreetPrefixName2 end                                                           as street3,
      //adrc.StreetPrefixName2 as street3,
      adrc.StreetPrefixName1                                                                                                                                                               as street2,
      adrc.StreetName                                                                                                                                                                      as street1,
      adrc.HouseNumber                                                                                                                                                                     as adress_house,
      case when kna1.IsOneTimeAccount is not initial then kna1.IsOneTimeAccount else supplier.IsOneTimeAccount end                                                                         as IsOneTimeAccount,
      case when supplier.Supplier is not initial then supplier.TaxNumber1 else  kna1.TaxNumber1     end                                                                                    as MST,
      case when supplier.Supplier is not initial then supplier.FaxNumber  else  kna1.FaxNumber           end                                                                               as Fax,
      case when supplier.Supplier is not initial then supplier.PhoneNumber1  else kna1.TelephoneNumber1          end                                                                       as Phone,
      bank.BankAccount                                                                                                                                                                     as BankAccount,

      email.EmailAddress,
      but000.BusinessPartnerCategory                                                                                                                                                       as BP_cate,
      bank.BankName,
      bank.BankNumber,
      but000.FormOfAddress,
      Fax._AddressCommunicationRemark.CommunicationRemarkText



}
