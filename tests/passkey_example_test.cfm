<cfsetting showdebugoutput="false">
<cfset service = new src.PasskeyService()>

<cffunction name="check" returntype="void" output="false">
	<cfargument name="condition" type="boolean" required="true">
	<cfargument name="message" type="string" required="true">
	<cfif NOT arguments.condition>
		<cfthrow type="PasskeyTest" message="#arguments.message#">
	</cfif>
</cffunction>

<cfset registered = service.registerPasskey(service.exampleRegistration())>
<cfset check(registered.ok, "Example passkey registration failed: " & registered.error)>
<cfset check(registered.credentialId EQ "YMEfgWNyLHL9okii61ggo6baNQnffIoY9jHt7WgE3u4", "Registration did not return the sample credential id")>

<cfset verified = service.verifyPasskey(service.exampleAuthentication(), service.exampleStoredCredential())>
<cfset check(verified.ok, "Example passkey verification failed: " & verified.error)>
<cfset check(verified.credentialId EQ "BqUUviV2grV9HJYvEWLnMqqLAIh99UjCkSQuiqRxJ6c", "Verification did not return the sample credential id")>

<cfset tampered = service.exampleAuthentication()>
<cfset tampered.response.signature = "a" & tampered.response.signature>
<cfset rejected = service.verifyPasskey(tampered, service.exampleStoredCredential())>
<cfset check(NOT rejected.ok, "A changed signature must fail verification")>

<cfcontent type="text/plain; charset=utf-8" reset="true"><cfoutput>passkey_example_test: PASS</cfoutput>
