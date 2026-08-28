@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: 'Variant'
}
@ObjectModel: {
  sapObjectNodeType.name: 'ZVARIANT'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_VARIANT
  provider contract transactional_query
  as projection on ZR_VARIANT
  association [1..1] to ZR_VARIANT as _BaseEntity on $projection.VariantName = _BaseEntity.VariantName
{
  key VariantName,
      VariantDescription,
      @ObjectModel.text.element: ['FullNameCreatedBy']
      @Semantics: {
        user.createdBy: true
      }
      CreatedBy,
      @Semantics: {
        systemDateTime.createdAt: true
      }
      CreatedAt,
      @ObjectModel.text.element: ['FullNameChangedBy']
      @Semantics: {
        user.localInstanceLastChangedBy: true
      }
      LocalLastChangedBy,
      @Semantics: {
        systemDateTime.localInstanceLastChangedAt: true
      }
      LocalLastChangedAt,
      @Semantics: {
        systemDateTime.lastChangedAt: true
      }
      LastChangedAt,

      _UserCreated.PersonFullName as FullNameCreatedBy,
      _UserChanged.PersonFullName as FullNameChangedBy,
      _BaseEntity,

      /* Associations */
      _Item : redirected to composition child ZC_VARIANT_I
}
