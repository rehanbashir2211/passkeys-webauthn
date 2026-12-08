<cfcomponent>
	<cfset libpaths = []>
	<cfset arrayAppend(libpaths, expandPath("./lib/webauthn4j-0.21.0.wso2v1.jar"))>
	<cfset this.name = "passkeys_webauthn">
	<cfset this.sessionManagement = false>
	<cfset this.setClientCookies = false>
	<cfset this.javaSettings = {
		loadPaths: libpaths,
		loadColdFusionClassPath: true,
		reloadOnChange: true
	}>
</cfcomponent>
