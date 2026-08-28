@AccessControl.authorizationCheck: #MANDATORY

@EndUserText.label: 'FSV - Item'

@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true

@ObjectModel.sapObjectNodeType.name: 'ZFSV'

define root view entity ZC_FSV
  provider contract transactional_query
  as projection on ZR_FSV

  association [1..1] to ZR_FSV as _BaseEntity
    on  $projection.StatementVersion = _BaseEntity.StatementVersion
    and $projection.NodeID           = _BaseEntity.NodeID

{
  key StatementVersion,
  key NodeID,

      NodeDescription,
      Note,

      @Consumption.valueHelpDefinition: [ { useForValidation: true,
                                            distinctValues: true,
                                            label: 'Payment Difference Reason Help',
                                            entity: { name: 'ZI_PaymentDiffReasonVH',
                                                      element: 'PaymentDifferenceReason' } } ]
      @ObjectModel.text.element: [ 'ReasonLongText' ]
      PaymentDiffReason,

      _ReasonText.PaymentDifferenceReasonDesc as ReasonLongText : localized,
      Sequence,
      IsBold,
      IsItalic,
      IsHidden,
      IsHiddenAmount,

      @Semantics.user.createdBy: true
      CreatedBy,

      @Semantics.systemDateTime.createdAt: true
      CreatedAt,

      @Semantics.user.localInstanceLastChangedBy: true
      LocalLastChangedBy,

      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      LocalLastChangedAt,

      @Semantics.systemDateTime.lastChangedAt: true
      LastChangedAt,

      _BaseEntity,
      _ReasonText
}
