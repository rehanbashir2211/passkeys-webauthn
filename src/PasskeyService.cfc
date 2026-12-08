<cfcomponent output="false">

	<cffunction name="registerPasskey" access="public" returntype="struct" output="false">
		<cfargument name="credential" type="struct" required="true">

		<cfset var result = {"ok"=false, "credentialId"="", "error"=""}>
		<cfset var rpId = "localhost">
		<cfset var base64UrlUtil = "">
		<cfset var collectedClientData = "">
		<cfset var origin = "">
		<cfset var challenge = "">
		<cfset var tokenBindingId = "">
		<cfset var serverProperty = "">
		<cfset var transports = "">
		<cfset var registrationRequest = "">
		<cfset var registrationParameters = "">
		<cfset var webAuthnManager = "">

		<cftry>
			<cfset base64UrlUtil = createObject("java", "com.webauthn4j.util.Base64UrlUtil")>
			<cfset collectedClientData = deserializeJSON(toString(base64UrlUtil.decode(arguments.credential.response.clientDataJSON)))>
			<cfset origin = createObject("java", "com.webauthn4j.data.client.Origin").init(collectedClientData.origin)>
			<cfset challenge = createObject("java", "com.webauthn4j.data.client.challenge.DefaultChallenge").init(collectedClientData.challenge)>
			<cfset tokenBindingId = base64UrlUtil.decode("")>
			<cfset serverProperty = createObject("java", "com.webauthn4j.server.ServerProperty").init(origin, rpId, challenge, tokenBindingId)>
			<cfset transports = createObject("java", "java.util.HashSet").init()>
			<cfset transports.add("internal")>
			<cfset registrationRequest = createObject("java", "com.webauthn4j.data.RegistrationRequest").init(
				base64UrlUtil.decode(arguments.credential.response.attestationObject),
				base64UrlUtil.decode(arguments.credential.response.clientDataJSON),
				transports
			)>
			<cfset registrationParameters = createObject("java", "com.webauthn4j.data.RegistrationParameters").init(serverProperty, false)>
			<cfset webAuthnManager = createObject("java", "com.webauthn4j.WebAuthnManager").createNonStrictWebAuthnManager()>
			<cfset webAuthnManager.validate(registrationRequest, registrationParameters)>
			<cfset result.ok = true>
			<cfset result.credentialId = arguments.credential.id>
			<cfcatch type="any">
				<cfset result.error = cfcatch.message>
			</cfcatch>
		</cftry>
		<cfreturn result>
	</cffunction>

	<cffunction name="verifyPasskey" access="public" returntype="struct" output="false">
		<cfargument name="assertion" type="struct" required="true">
		<cfargument name="storedCredential" type="struct" required="true">

		<cfset var result = {"ok"=false, "credentialId"="", "error"=""}>
		<cfset var rpId = "localhost">
		<cfset var base64UrlUtil = "">
		<cfset var collectedClientData = "">
		<cfset var origin = "">
		<cfset var challenge = "">
		<cfset var tokenBindingId = "">
		<cfset var serverProperty = "">
		<cfset var authenticationRequest = "">
		<cfset var objectConverter = "">
		<cfset var transports = "">
		<cfset var registrationRequest = "">
		<cfset var attestationObjectConverter = "">
		<cfset var attestationObject = "">
		<cfset var authenticator = "">
		<cfset var authenticationParameters = "">
		<cfset var webAuthnManager = "">
		<cfset var authenticationData = "">

		<cftry>
			<cfset base64UrlUtil = createObject("java", "com.webauthn4j.util.Base64UrlUtil")>
			<cfset collectedClientData = deserializeJSON(toString(base64UrlUtil.decode(arguments.assertion.response.clientDataJSON)))>
			<cfset origin = createObject("java", "com.webauthn4j.data.client.Origin").init(collectedClientData.origin)>
			<cfset challenge = createObject("java", "com.webauthn4j.data.client.challenge.DefaultChallenge").init(collectedClientData.challenge)>
			<cfset tokenBindingId = base64UrlUtil.decode("")>
			<cfset serverProperty = createObject("java", "com.webauthn4j.server.ServerProperty").init(origin, rpId, challenge, tokenBindingId)>
			<cfset authenticationRequest = createObject("java", "com.webauthn4j.data.AuthenticationRequest").init(
				base64UrlUtil.decode(arguments.assertion.rawId),
				base64UrlUtil.decode(arguments.assertion.response.userHandle),
				base64UrlUtil.decode(arguments.assertion.response.authenticatorData),
				base64UrlUtil.decode(arguments.assertion.response.clientDataJSON),
				base64UrlUtil.decode(arguments.assertion.response.signature)
			)>
			<cfset objectConverter = createObject("java", "com.webauthn4j.converter.util.ObjectConverter").init()>
			<cfset transports = createObject("java", "java.util.HashSet").init()>
			<cfset transports.add("internal")>
			<cfset registrationRequest = createObject("java", "com.webauthn4j.data.RegistrationRequest").init(
				base64UrlUtil.decode(arguments.storedCredential.response.attestationObject),
				base64UrlUtil.decode(arguments.storedCredential.response.clientDataJSON),
				transports
			)>
			<cfset attestationObjectConverter = createObject("java", "com.webauthn4j.converter.AttestationObjectConverter").init(objectConverter)>
			<cfset attestationObject = attestationObjectConverter.convert(registrationRequest.getAttestationObject())>
			<cfset authenticator = createObject("java", "com.webauthn4j.authenticator.AuthenticatorImpl").init(
				attestationObject.getAuthenticatorData().getAttestedCredentialData(),
				attestationObject.getAttestationStatement(),
				attestationObject.getAuthenticatorData().getSignCount()
			)>
			<cfset authenticationParameters = createObject("java", "com.webauthn4j.data.AuthenticationParameters").init(serverProperty, authenticator, false, false)>
			<cfset webAuthnManager = createObject("java", "com.webauthn4j.WebAuthnManager").createNonStrictWebAuthnManager()>
			<cfset authenticationData = webAuthnManager.parse(authenticationRequest)>
			<cfset webAuthnManager.validate(authenticationData, authenticationParameters)>
			<cfset result.ok = true>
			<cfset result.credentialId = arguments.assertion.id>
			<cfcatch type="any">
				<cfset result.error = cfcatch.message>
			</cfcatch>
		</cftry>
		<cfreturn result>
	</cffunction>

	<cffunction name="exampleRegistration" access="public" returntype="struct" output="false">
		<cfreturn readSample("registration.json")>
	</cffunction>

	<cffunction name="exampleStoredCredential" access="public" returntype="struct" output="false">
		<cfreturn readSample("stored-credential.json")>
	</cffunction>

	<cffunction name="exampleAuthentication" access="public" returntype="struct" output="false">
		<cfreturn readSample("authentication.json")>
	</cffunction>

	<cffunction name="readSample" access="private" returntype="struct" output="false">
		<cfargument name="fileName" type="string" required="true">
		<cfset var path = getDirectoryFromPath(getCurrentTemplatePath()) & "../samples/" & arguments.fileName>
		<cfreturn deserializeJSON(fileRead(path))>
	</cffunction>

</cfcomponent>
