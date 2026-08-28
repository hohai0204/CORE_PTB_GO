@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'User value help'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@UI.presentationVariant:
[{
     sortOrder: [{ by: 'FullName', direction: #DESC }],
     visualizations: [{ type: #AS_LINEITEM}]
}]

define view entity ZI_USER_VLH
  as select from I_BusinessPartner 
{
  key concat( 'CB', I_BusinessPartner.BusinessPartner ) as UserID,
      I_BusinessPartner.BusinessPartnerFullName         as FullName,
      I_BusinessPartner.FirstName,
      I_BusinessPartner.LastName
} where I_BusinessPartner.BusinessPartnerGrouping = 'BPEE'
