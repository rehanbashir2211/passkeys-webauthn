<cfsetting showdebugoutput="false">
<cfset service = new src.PasskeyService()>
<cfset registration = service.exampleRegistration()>
<cfset storedCredential = service.exampleStoredCredential()>
<cfset authentication = service.exampleAuthentication()>
<cfset registered = service.registerPasskey(registration)>
<cfset verified = service.verifyPasskey(authentication, storedCredential)>
<cfset example = {
	"register" = registered,
	"verify" = verified
}>
<cfheader name="Cache-Control" value="no-store">
<cfcontent type="application/json; charset=utf-8" reset="true"><cfoutput>#serializeJSON(example)#</cfoutput>
