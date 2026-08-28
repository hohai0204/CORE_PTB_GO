@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZFSV'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZR_FSV
  as select from ztb_fsv as StatementVersion
  association [1..*] to ZI_PaymentDiffReasonVH as _ReasonText on  _ReasonText.CompanyCode             = '1000'
                                                              and _ReasonText.PaymentDifferenceReason = $projection.PaymentDiffReason
{
  key statement_version     as StatementVersion,
  key node_id               as NodeID,
      node_description      as NodeDescription,
      note                  as Note,
      payment_diff_reason   as PaymentDiffReason,
      reason_long_text      as ReasonLongText,
      sequence              as Sequence,
      is_bold               as IsBold,
      is_italic             as IsItalic,
      is_hidden             as IsHidden,
      is_hidden_amount      as IsHiddenAmount,
      @Semantics.user.createdBy: true
      created_by            as CreatedBy,
      @Semantics.systemDateTime.createdAt: true
      created_at            as CreatedAt,
      @Semantics.user.localInstanceLastChangedBy: true
      local_last_changed_by as LocalLastChangedBy,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      local_last_changed_at as LocalLastChangedAt,
      @Semantics.systemDateTime.lastChangedAt: true
      last_changed_at       as LastChangedAt,

      _ReasonText
}
