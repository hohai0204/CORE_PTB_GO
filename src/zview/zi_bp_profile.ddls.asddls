@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'View Entity for BP Profile General'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZI_BP_PROFILE
  as select from ZI_BP as BusinessPartner
{
  key BusinessPartner.BusinessPartner,
      BusinessPartner.Name,
      BusinessPartner.Name1234      as nameZsd03,
      BusinessPartner.Name1234,
      case when BusinessPartner.IsOneTimeAccount is not initial
           then BusinessPartner.Address
           else concat(
                concat(
                concat(
                concat_with_space( BusinessPartner.Street1, BusinessPartner.Street2, 1 ),
                                   BusinessPartner.Street3),
                                   BusinessPartner.Street4),
                                   BusinessPartner.Street5)
           end                      as ADDRESS,
      case when BusinessPartner.IsOneTimeAccount is not initial
           then BusinessPartner.Address
           else concat_with_space(
                concat_with_space(
                concat_with_space(
                concat_with_space(BusinessPartner.Street1, BusinessPartner.Street2, 1 ),
                                  BusinessPartner.Street3, 1),
                                  BusinessPartner.Street4, 1),
                                  BusinessPartner.Street5, 1)
           end                      as AddZsd03,
      case when BusinessPartner.IsOneTimeAccount is not initial
           then BusinessPartner.Address
           else concat_with_space(
                concat_with_space(
                concat_with_space(
                concat_with_space(BusinessPartner.Street1, BusinessPartner.Street2, 1 ),
                                  BusinessPartner.Street3, 1),
                                  BusinessPartner.Street4, 1),
                                  BusinessPartner.Street5, 1)
           end                      as Adress12345,
      BusinessPartner.CityName,
      BusinessPartner.PostalCode,
      BusinessPartner.IsOneTimeAccount,
      BusinessPartner.MST,
      BusinessPartner.Fax,
      BusinessPartner.Phone,
      BusinessPartner.BankAccount,
      BusinessPartner.BankName,
      BusinessPartner.BankNumber,
      BusinessPartner.EmailAddress,
      BusinessPartner.BPCategory,
      BusinessPartner.FormOfAddress as AddressTitle,
      BusinessPartner.CommunicationRemarkText
}
