@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection View for ZC_VARIANT_I'
@Metadata.ignorePropagatedAnnotations: false
@Metadata.allowExtensions: true
define view entity ZC_VARIANT_I
  as projection on ZI_VARIANT_I
{
  key VariantName,
  key Line,

      @Consumption.valueHelpDefinition: [ { entity: { name: 'ZI_OPTION_F4', element: 'value_low' },
                                            distinctValues: true,
                                             label  : 'Option - Value Help', useForValidation: true
                                            } ]
      Zoption,
      @Consumption.valueHelpDefinition: [ { entity: { name: 'ZI_SIGN_F4', element: 'value_low' },
                                            distinctValues: true,
                                             label  : 'Sign - Value Help', useForValidation: true
                                            } ]
      Zsign,
      Zlow,
      Zhigh,
      ValueDesc,
      CreatedBy,
      CreatedAt,
      LocalLastChangedBy,
      LocalLastChangedAt,
      LastChangedAt,
      /* Associations */
      _Header : redirected to parent ZC_VARIANT
}
