Shader "VRZone/Shader Catcher"
{
	Properties {
		_Color ("Main Color", Color) = (0,0,0,0)
        _ShadowAlpha ("Shadow Alpha", Float) = 1.0
	}
	SubShader {
		Tags {"Queue" = "Geometry" "RenderType" = "Opaque"}
 
		Pass {
			Tags {"LightMode" = "ForwardBase"}
            Blend OneMinusSrcAlpha SrcAlpha
			CGPROGRAM
				#pragma vertex vert
				#pragma fragment frag
				#pragma multi_compile_fwdbase
				#pragma fragmentoption ARB_fog_exp2
				#pragma fragmentoption ARB_precision_hint_fastest
				
				#include "UnityCG.cginc"
				#include "AutoLight.cginc"
				
				struct v2f
				{
					float4	pos			: SV_POSITION;
					float2	uv			: TEXCOORD0;
					LIGHTING_COORDS(1,2)
				};
 
				float4 _MainTex_ST;
                float4 _Color;
                float _ShadowAlpha;
 
				v2f vert (appdata_tan v)
				{
					v2f o;
					
					o.pos = UnityObjectToClipPos( v.vertex);
					o.uv = TRANSFORM_TEX (v.texcoord, _MainTex).xy;
					TRANSFER_VERTEX_TO_FRAGMENT(o);
					return o;
				}
 
				fixed4 frag(v2f i) : COLOR
				{
					// float4 atten = LIGHT_ATTENUATION(i);	// Light attenuation + shadows.
					float4 atten = SHADOW_ATTENUATION(i); // Shadows ONLY.
                    atten = float4(0, 0, 0, atten.w);
                    atten += float4(1, 0, 0, 0);
                    if(atten.w < 0.9)
                    {
                        atten.w =_ShadowAlpha;
                    }
					return atten * _Color;
				}
			ENDCG
		}
 
		Pass {
			Tags {"LightMode" = "ForwardAdd"}
			Blend One One
			CGPROGRAM
				#pragma vertex vert
				#pragma fragment frag
				#pragma multi_compile_fwdadd_fullshadows
				#pragma fragmentoption ARB_fog_exp2
				#pragma fragmentoption ARB_precision_hint_fastest
				
				#include "UnityCG.cginc"
				#include "AutoLight.cginc"
				
				struct v2f
				{
					float4	pos			: SV_POSITION;
					float2	uv			: TEXCOORD0;
					LIGHTING_COORDS(1,2)
				};
 
				float4 _MainTex_ST;
                float4 _Color;
 
				v2f vert (appdata_tan v)
				{
					v2f o;
					
					o.pos = UnityObjectToClipPos( v.vertex);
					o.uv = TRANSFORM_TEX (v.texcoord, _MainTex).xy;
					TRANSFER_VERTEX_TO_FRAGMENT(o);
					return o;
				}
 
				sampler2D _MainTex;
 
				fixed4 frag(v2f i) : COLOR
				{
					fixed atten = LIGHT_ATTENUATION(i);	// Light attenuation + shadows.
					// fixed atten = SHADOW_ATTENUATION(i); // Shadows ONLY.
					atten = float4(0, 0, 0, atten.w);
                    atten += float4(1, 0, 0, 0);
                    if(atten.w < 0.9)
                    {
                        atten.w =_ShadowAlpha;
                    }
					return atten * _Color;
				}
			ENDCG
		}
	}
	FallBack "VertexLit"
}