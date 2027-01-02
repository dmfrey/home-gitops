
locals {
  # Gated by envoy.admins OR envoy.operators instead of their display group.
  envoy_apps = ["envoy", "envoy-mcp"]

  applications = {
    affine = {
      client_id     = var.AFFINE_CLIENT_ID
      client_secret = var.AFFINE_CLIENT_SECRET
      group         = "home"
      icon_url      = "https://raw.githubusercontent.com/dmfrey/home-gitops/main/docs/src/assets/icons/affine.svg"
      redirect_uri  = "https://affine.${var.CLUSTER_DOMAIN}/oauth/callback"
      launch_url    = "https://affine.${var.CLUSTER_DOMAIN}/"
    },
    autobrr = {
      client_id     = var.AUTOBRR_CLIENT_ID
      client_secret = var.AUTOBRR_CLIENT_SECRET
      group         = "downloads"
      icon_url      = "https://raw.githubusercontent.com/walkxcode/dashboard-icons/main/png/autobrr.png"
      redirect_uri  = "https://autobrr.${var.CLUSTER_DOMAIN}/api/auth/oidc/callback"
      launch_url    = "https://autobrr.${var.CLUSTER_DOMAIN}/"
    },
    envoy = {
      client_id     = var.ENVOY_CLIENT_ID
      client_secret = var.ENVOY_CLIENT_SECRET
      # Launcher grouping only; access is envoy.admins / envoy.operators.
      group         = "monitoring"
      icon_url      = "https://raw.githubusercontent.com/walkxcode/dashboard-icons/main/png/loki.png"
      # One provider serves both Project Envoy deployments (production and
      # staging): the redirect URI is the only thing that differs.
      redirect_uris = [
        { matching_mode = "strict", url = "https://project-envoy.${var.CLUSTER_DOMAIN}/login/oauth2/code/sso" },
        { matching_mode = "strict", url = "https://project-envoy-staging.${var.CLUSTER_DOMAIN}/login/oauth2/code/sso" },
        # Authentik only honors post_logout_redirect_uri for entries of type
        # "logout"; without these, Sign out ends on Authentik's logged-out page.
        { matching_mode = "strict", url = "https://project-envoy.${var.CLUSTER_DOMAIN}/", redirect_uri_type = "logout" },
        { matching_mode = "strict", url = "https://project-envoy-staging.${var.CLUSTER_DOMAIN}/", redirect_uri_type = "logout" },
      ]
      launch_url    = "https://project-envoy.${var.CLUSTER_DOMAIN}/"
    },
    # Public PKCE client for MCP clients (Claude Code and others); Authentik
    # has no dynamic client registration. The client id is not a secret, so it
    # is literal and there is no 1Password item. Same issuer-per-provider
    # layout gives /application/o/envoy-mcp/.
    envoy-mcp = {
      client_id   = "envoy-mcp"
      client_type = "public"
      # client_credentials is for the envoy-deployer service account only
      # (home-gitops#5605, see directory.tf): Envoy trusts exactly one token
      # issuer (this provider's), shared by its MCP and deploy endpoints.
      grant_types = ["authorization_code", "refresh_token", "client_credentials"]
      group       = "monitoring"
      icon_url    = "https://raw.githubusercontent.com/walkxcode/dashboard-icons/main/png/loki.png"
      redirect_uris = [
        { matching_mode = "regex", url = "http://(localhost|127\\.0\\.0\\.1):\\d+/.*" },
      ]
      launch_url = "https://project-envoy.${var.CLUSTER_DOMAIN}/"
    },
    freshrss = {
      client_id     = var.FRESHRSS_CLIENT_ID
      client_secret = var.FRESHRSS_CLIENT_SECRET
      group         = "home"
      icon_url      = "https://raw.githubusercontent.com/dmfrey/home-gitops/main/docs/src/assets/icons/freshrss.png"
      redirect_uri  = "https://rss.${var.CLUSTER_DOMAIN}/i/oidc/"
      launch_url    = "https://rss.${var.CLUSTER_DOMAIN}/"
    },
    gatus = {
      client_id     = var.GATUS_CLIENT_ID
      client_secret = var.GATUS_CLIENT_SECRET
      group         = "monitoring"
      icon_url      = "https://raw.githubusercontent.com/dmfrey/home-gitops/main/docs/src/assets/icons/gatus.svg"
      redirect_uri  = "https://status.${var.CLUSTER_DOMAIN}/authorization-code/callback"
      launch_url    = "https://status.${var.CLUSTER_DOMAIN}/"
    },
    grafana = {
      client_id     = var.GRAFANA_CLIENT_ID
      client_secret = var.GRAFANA_CLIENT_SECRET
      group         = "monitoring"
      icon_url      = "https://raw.githubusercontent.com/walkxcode/dashboard-icons/main/png/grafana.png"
      redirect_uri  = "https://grafana.${var.CLUSTER_DOMAIN}/login/generic_oauth"
      launch_url    = "https://grafana.${var.CLUSTER_DOMAIN}/login/generic_oauth"
    },
    jellyfin = {
      client_id              = var.JELLYFIN_CLIENT_ID
      client_secret          = var.JELLYFIN_CLIENT_SECRET
      group                  = "media"
      icon_url               = "https://raw.githubusercontent.com/dmfrey/home-gitops/main/docs/src/assets/icons/jellyfin.png"
      redirect_uri           = "https?://jellyfin\\.${var.CLUSTER_DOMAIN}/sso/OID/.*"
      redirect_uri_mode      = "regex"
      launch_url             = "https://jellyfin.${var.CLUSTER_DOMAIN}/sso/OID/start/authentik"
    },
    linkwarden = {
      client_id     = var.LINKWARDEN_CLIENT_ID
      client_secret = var.LINKWARDEN_CLIENT_SECRET
      group         = "home"
      icon_url      = "https://raw.githubusercontent.com/dmfrey/home-gitops/main/docs/src/assets/icons/linkwarden.png"
      redirect_uri  = "https://bookmarks.${var.CLUSTER_DOMAIN}/api/v1/auth/callback/authentik"
      launch_url    = "https://bookmarks.${var.CLUSTER_DOMAIN}/"
    },
    openweb = {
      client_id     = var.OPENWEB_CLIENT_ID
      client_secret = var.OPENWEB_CLIENT_SECRET
      group         = "ai"
      icon_url      = "https://raw.githubusercontent.com/dmfrey/home-gitops/main/docs/src/assets/icons/openweb-ui.png"
      redirect_uri  = "https://openweb.${var.CLUSTER_DOMAIN}/oauth/oidc/callback"
      launch_url    = "https://openweb.${var.CLUSTER_DOMAIN}/"
    },
    pinepods = {
      client_id     = var.PINEPODS_CLIENT_ID
      client_secret = var.PINEPODS_CLIENT_SECRET
      group         = "media"
      icon_url      = "https://raw.githubusercontent.com/dmfrey/home-gitops/main/docs/src/assets/icons/pinepods.png"
      redirect_uri  = "https://podcasts.${var.CLUSTER_DOMAIN}/api/auth/callback"
      launch_url    = "https://podcasts.${var.CLUSTER_DOMAIN}/"
    },
    romm = {
      client_id     = var.ROMM_CLIENT_ID
      client_secret = var.ROMM_CLIENT_SECRET
      group         = "games"
      icon_url      = "https://raw.githubusercontent.com/dmfrey/home-gitops/main/docs/src/assets/icons/romm.png"
      redirect_uri  = "https://romm.${var.CLUSTER_DOMAIN}/api/oauth/openid"
      launch_url    = "https://romm.${var.CLUSTER_DOMAIN}/"
    },
    spring-dev = {
      client_id     = var.SPRING_DEV_CLIENT_ID
      client_secret = var.SPRING_DEV_CLIENT_SECRET
      group         = "developers"
      icon_url      = "https://raw.githubusercontent.com/dmfrey/home-gitops/main/docs/src/assets/icons/spring-boot.png"
      redirect_uri  = "https://spring-dev-gateway.${var.CLUSTER_DOMAIN}/login/oauth2/code/sso"
      launch_url    = "https://spring-dev-gateway.${var.CLUSTER_DOMAIN}/"
    },
    spring-notes = {
      client_id     = var.SPRING_NOTES_CLIENT_ID
      client_secret = var.SPRING_NOTES_CLIENT_SECRET
      client_type   = "public"
      group         = "developers"
      icon_url      = "https://raw.githubusercontent.com/dmfrey/home-gitops/main/docs/src/assets/icons/spring-boot.png"
      redirect_uri  = "https://spring-notes.${var.CLUSTER_DOMAIN}/"
      launch_url    = "https://spring-notes.${var.CLUSTER_DOMAIN}/"
    },
    stigs = {
      client_id     = var.STIGS_CLIENT_ID
      client_secret = var.STIGS_CLIENT_SECRET
      # client_type omitted -> defaults to "confidential". stigs does
      # server-side OAuth2 login (BFF pattern, real client secret used by
      # the backend) - not frontend PKCE like spring-notes, which is why
      # this was wrongly "public" before (copied without knowing stigs'
      # actual auth architecture).
      group         = "developers"
      icon_url      = "https://raw.githubusercontent.com/dmfrey/home-gitops/main/docs/src/assets/icons/spring-boot.png"
      # Spring Security's default OAuth2-login callback path
      # (/login/oauth2/code/{registrationId}) - not the frontend root.
      # Same-origin reverse proxy routes /login/** here to the backend.
      # registrationId is being renamed oidc -> sso in a new image build.
      # Both stay registered until the new image is confirmed live -
      # replacing outright would break login for pods still on the old
      # image the moment this applies, since Authentik would reject their
      # .../code/oidc callback as soon as that URI is deregistered.
      redirect_uris = [
        { matching_mode = "strict", url = "https://stigs.${var.CLUSTER_DOMAIN}/login/oauth2/code/oidc" }, # remove once the sso-renamed image is confirmed live
        { matching_mode = "strict", url = "https://stigs.${var.CLUSTER_DOMAIN}/login/oauth2/code/sso" },
      ]
      launch_url    = "https://stigs.${var.CLUSTER_DOMAIN}/"
    },
    dependency-track = {
      client_id     = var.DEPENDENCY_TRACK_CLIENT_ID
      client_secret = var.DEPENDENCY_TRACK_CLIENT_SECRET
      client_type   = "public"
      group         = "infrastructure"
      icon_url      = "https://raw.githubusercontent.com/walkxcode/dashboard-icons/main/png/dependency-track.png"
      redirect_uri  = "https://dtrack.${var.CLUSTER_DOMAIN}/static/oidc-callback.html"
      launch_url    = "https://dtrack.${var.CLUSTER_DOMAIN}/"
    },
    immich = {
      client_id     = var.IMMICH_CLIENT_ID
      client_secret = var.IMMICH_CLIENT_SECRET
      group         = "media"
      icon_url      = "https://raw.githubusercontent.com/walkxcode/dashboard-icons/main/png/immich.png"
      redirect_uris = [
        { matching_mode = "strict", url = "https://photos.${var.CLUSTER_DOMAIN}/auth/login" },
        { matching_mode = "strict", url = "https://photos.${var.CLUSTER_DOMAIN}/user-settings" },
        { matching_mode = "strict", url = "app.immich:///oauth-callback" },
      ]
      launch_url    = "https://photos.${var.CLUSTER_DOMAIN}/"
      extra_scopes  = [authentik_property_mapping_provider_scope.immich_role.id]
    },
    homepage = {
      client_id     = var.HOMEPAGE_CLIENT_ID
      client_secret = var.HOMEPAGE_CLIENT_SECRET
      group         = "home"
      icon_url      = "https://raw.githubusercontent.com/walkxcode/dashboard-icons/main/png/homepage.png"
      redirect_uri  = "https://homepage.${var.CLUSTER_DOMAIN}/api/auth/callback/homepage-oidc"
      launch_url    = "https://homepage.${var.CLUSTER_DOMAIN}/"
    },
    # Family page: media apps only, open to the Media group.
    homepage-media = {
      client_id     = var.HOMEPAGE_MEDIA_CLIENT_ID
      client_secret = var.HOMEPAGE_MEDIA_CLIENT_SECRET
      group         = "media"
      icon_url      = "https://raw.githubusercontent.com/walkxcode/dashboard-icons/main/png/homepage.png"
      redirect_uri  = "https://media.${var.CLUSTER_DOMAIN}/api/auth/callback/homepage-oidc"
      launch_url    = "https://media.${var.CLUSTER_DOMAIN}/"
    }
  }

  proxy_applications = {
    excalidraw = {
      group         = "home"
      icon_url      = "https://raw.githubusercontent.com/dmfrey/home-gitops/main/docs/src/assets/icons/excalidraw.png"
      external_host = "https://excalidraw.${var.CLUSTER_DOMAIN}"
      launch_url    = "https://excalidraw.${var.CLUSTER_DOMAIN}/"
    }
    opencode = {
      group         = "ai"
      icon_url      = "https://raw.githubusercontent.com/walkxcode/dashboard-icons/main/png/opencode.png"
      external_host = "https://opencode.${var.CLUSTER_DOMAIN}"
      launch_url    = "https://opencode.${var.CLUSTER_DOMAIN}/"
    }
    sonarr = {
      group         = "media"
      icon_url      = "https://raw.githubusercontent.com/walkxcode/dashboard-icons/main/png/sonarr.png"
      external_host = "https://sonarr.${var.CLUSTER_DOMAIN}"
      launch_url    = "https://sonarr.${var.CLUSTER_DOMAIN}/"
    }
    radarr = {
      group         = "media"
      icon_url      = "https://raw.githubusercontent.com/walkxcode/dashboard-icons/main/png/radarr.png"
      external_host = "https://radarr.${var.CLUSTER_DOMAIN}"
      launch_url    = "https://radarr.${var.CLUSTER_DOMAIN}/"
    }
    lidarr = {
      group         = "media"
      icon_url      = "https://raw.githubusercontent.com/walkxcode/dashboard-icons/main/png/lidarr.png"
      external_host = "https://lidarr.${var.CLUSTER_DOMAIN}"
      launch_url    = "https://lidarr.${var.CLUSTER_DOMAIN}/"
    }
  }
}

resource "authentik_provider_oauth2" "oauth2" {
  for_each              = local.applications
  name                  = each.key
  client_id             = each.value.client_id
  client_secret         = try(each.value.client_secret, null)
  client_type           = try(each.value.client_type, "confidential")
  authorization_flow    = authentik_flow.provider-authorization-implicit-consent.uuid
  authentication_flow   = authentik_flow.authentication.uuid
  # default-provider-invalidation-flow has no stages: it only ends the app's
  # session and leaves the Authentik one alive, so "sign out" in Envoy signed
  # straight back in (2026-10-13). Envoy's apps use the flow with a logout stage.
  invalidation_flow     = contains(local.envoy_apps, each.key) ? authentik_flow.invalidation.uuid : data.authentik_flow.default-provider-invalidation-flow.id
  property_mappings = concat(
    data.authentik_property_mapping_provider_scope.oauth2.ids,
    [authentik_property_mapping_provider_scope.email_verified.id],
    [authentik_property_mapping_provider_scope.groups.id],
    try(each.value.extra_scopes, []),
  )
  access_token_validity = "hours=4"
  signing_key           = data.authentik_certificate_key_pair.generated.id
  # Explicit: left unset, this comes back empty from the API on newly-created
  # providers (confirmed on immich - "grant_types": [] rejected every
  # authorization_code request with "Invalid grant_type for provider"), even
  # though older providers created before this had a full default list.
  grant_types = try(each.value.grant_types, ["authorization_code", "refresh_token"])
  # apps needing more than one redirect (e.g. web + mobile) set redirect_uris
  # (a list); everything else keeps the single redirect_uri/redirect_uri_mode
  # shorthand, wrapped into a one-element list here.
  #
  # redirect_uri_type is set explicitly (default "authorization"): authentik
  # returns it on every entry, so leaving it unset made every plan show the
  # whole list as changed and the provisioner re-applied all 17 providers
  # every 15 minutes (home-gitops#6032).
  allowed_redirect_uris = [
    for u in try(each.value.redirect_uris, [
      {
        matching_mode = try(each.value.redirect_uri_mode, "strict"),
        url           = each.value.redirect_uri,
      }
    ]) : merge({ redirect_uri_type = "authorization" }, u)
  ]
}

resource "authentik_application" "application" {
  for_each           = local.applications
  name               = title(each.key)
  slug               = each.key
  protocol_provider  = authentik_provider_oauth2.oauth2[each.key].id
  group              = authentik_group.default[each.value.group].name
  open_in_new_tab    = true
  meta_icon          = each.value.icon_url
  meta_launch_url    = each.value.launch_url
  # envoy has two alternative groups (admins or operators); the rest have one.
  policy_engine_mode = contains(local.envoy_apps, each.key) ? "any" : "all"
}

resource "authentik_provider_proxy" "proxy" {
  for_each              = local.proxy_applications
  name                  = each.key
  external_host         = each.value.external_host
  authorization_flow    = authentik_flow.provider-authorization-implicit-consent.uuid
  authentication_flow   = authentik_flow.authentication.uuid
  invalidation_flow     = data.authentik_flow.default-provider-invalidation-flow.id
  mode                  = "forward_single"
  access_token_validity = "hours=4"
}

resource "authentik_application" "proxy_application" {
  for_each           = local.proxy_applications
  name               = title(each.key)
  slug               = each.key
  protocol_provider  = authentik_provider_proxy.proxy[each.key].id
  group              = authentik_group.default[each.value.group].name
  open_in_new_tab    = true
  meta_icon          = each.value.icon_url
  meta_launch_url    = each.value.launch_url
  policy_engine_mode = "all"
}

resource "authentik_policy_binding" "proxy_application_policy_binding" {
  for_each = local.proxy_applications

  target = authentik_application.proxy_application[each.key].uuid
  group  = authentik_group.default[each.value.group].id
  order  = 0
}

# SAML provider for SonarQube (no client_id/secret — cert-based)
resource "authentik_provider_saml" "sonarqube" {
  name                = "sonarqube"
  authorization_flow  = authentik_flow.provider-authorization-implicit-consent.uuid
  authentication_flow = authentik_flow.authentication.uuid
  invalidation_flow   = data.authentik_flow.default-provider-invalidation-flow.id

  acs_url    = "https://sonarqube.${var.CLUSTER_DOMAIN}/oauth2/callback/saml"
  audience   = "sonarqube"
  sp_binding = "post"

  signing_kp = data.authentik_certificate_key_pair.generated.id

  property_mappings = [
    data.authentik_property_mapping_provider_saml.username.id,
    data.authentik_property_mapping_provider_saml.name.id,
    data.authentik_property_mapping_provider_saml.email.id,
    data.authentik_property_mapping_provider_saml.groups.id,
  ]
}

# Without a binding any signed-in user could launch SonarQube.
resource "authentik_policy_binding" "sonarqube" {
  target = authentik_application.sonarqube.uuid
  group  = authentik_group.default["infrastructure"].id
  order  = 0
}

resource "authentik_application" "sonarqube" {
  name               = "SonarQube"
  slug               = "sonarqube"
  protocol_provider  = authentik_provider_saml.sonarqube.id
  group              = authentik_group.default["infrastructure"].name
  open_in_new_tab    = true
  meta_icon          = "https://raw.githubusercontent.com/walkxcode/dashboard-icons/main/png/sonarqube.png"
  meta_launch_url    = "https://sonarqube.${var.CLUSTER_DOMAIN}/"
  policy_engine_mode = "all"
}
