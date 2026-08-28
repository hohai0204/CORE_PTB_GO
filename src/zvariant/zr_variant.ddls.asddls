@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZVARIANT'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZR_VARIANT
  as select from ztb_variant as Variant
  composition [0..*] of ZI_VARIANT_I as _Item
  association [0..1] to I_BusinessUserVH                  as _UserCreated                    on  _UserCreated.UserID = $projection.CreatedBy
  association [0..1] to I_BusinessUserVH                  as _UserChanged                    on  _UserChanged.UserID = $projection.LocalLastChangedBy
{
  key variant_name          as VariantName,
      variant_description   as VariantDescription,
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
      _UserCreated,
      _UserChanged,
      _Item // Make association public
}
