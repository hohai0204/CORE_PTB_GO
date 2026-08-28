@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS view for Bussiness Partner Info'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZCDS_BP_PROFILE
  as select from ZCDS_BP as BP
{
  BP.BusinessPartner,
  BP.name,
  BP.name1234                                                                                                                                                                                                                            as nameZsd03,
  BP.name1234,
  case when BP.IsOneTimeAccount is not initial then   BP.address
  else  concat(concat(concat(  concat_with_space(
              BP.street1, BP.street2, 1 ),  BP.street3),BP.street4), BP.street5) end                                                                                                                                                     as ADDRESS,
  case when BP.IsOneTimeAccount is not initial then   BP.address

  else  concat_with_space(concat_with_space(concat_with_space( concat_with_space(
  BP.street1, BP.street2, 1 ),  BP.street3, 1),BP.street4, 1), BP.street5, 1) end                                                                                                                                                        as AddZsd03,
  case when BP.IsOneTimeAccount is not initial then   BP.address

  else  concat_with_space(concat_with_space(concat_with_space( concat_with_space(
  BP.street1, BP.street2, 1 ),  BP.street3, 1),BP.street4, 1), BP.street5, 1) end                                                                                                                                                        as Adress12345,
  case
    when BP.IsOneTimeAccount is not initial
      then BP.address

    when ( BP.street2 is null or BP.street2 = '' )
     and ( BP.street3 is null or BP.street3 = '' )
     and ( BP.street4 is null or BP.street4 = '' )
     and ( BP.street5 is null or BP.street5 = '' )
      then BP.street1

    when ( BP.street3 is null or BP.street3 = '' )
     and ( BP.street4 is null or BP.street4 = '' )
     and ( BP.street5 is null or BP.street5 = '' )
      then concat( BP.street1, concat_with_space(',', BP.street2, 1 ) )

    when ( BP.street4 is null or BP.street4 = '' )
     and ( BP.street5 is null or BP.street5 = '' )
      then concat(
             concat( BP.street1, concat_with_space(',', BP.street2, 1 ) ),
             concat_with_space(',', BP.street3, 1 )
           )

    when ( BP.street5 is null or BP.street5 = '' )
      then concat(
             concat(
               concat( BP.street1, concat_with_space(',', BP.street2, 1 ) ),
               concat_with_space(',', BP.street3, 1 )
             ),
             concat_with_space(',', BP.street4, 1 )
           )

    else concat(
           concat(
             concat(
               concat( BP.street1, concat_with_space(',', BP.street2, 1 ) ),
               concat_with_space(',', BP.street3, 1 )
             ),
             concat_with_space(',', BP.street4, 1 )
           ),
           concat_with_space(',', BP.street5, 1 )
         )
  end                                                                                                                                                                                                                                    as ADDRESS_FI,
  BP.CityName,
  BP.PostalCode,
  BP.IsOneTimeAccount,
  BP.MST,
  BP.Fax,
  BP.Phone,
  BP.BankAccount,
  BP.BankName,
  BP.BankNumber,
  BP.EmailAddress,
  BP.BP_cate,
  BP.FormOfAddress                                                                                                                                                                                                                       as AddressTitle,
  BP.CommunicationRemarkText,
  case when BP.name234 is not initial then BP.name234
  else  BP.name1 end                                                                                                                                                                                                                     as name_n,
  case when BP.street1 is not initial then BP.street1
     else concat_with_space( concat_with_space( concat_with_space( concat_with_space( concat_with_space( concat_with_space(  BP.street2 , ',' , 1 ) , BP.street3 , 1 ) , ',' , 1 ) , BP.street4 , 1 ) , ',' , 1 ) , BP.street5 , 1 ) end as address_n

}
