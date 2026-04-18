--[[
  FiveHub API configuration.
  Set these in server.cfg or replace with your values.
  Example in server.cfg:
    set fivehub:baseUrl "https://fivehub.pro"
    set fivehub:apiKey "your-api-key"
    set fivehub:organizationId "optional-inherited-from-api-key"
]]

Config = {}

-- Base URL of your FiveHub API (no trailing slash)
-- Defaults to https://fivehub.pro
Config.BaseUrl = GetConvar("fivehub:baseUrl", "https://fivehub.pro")

-- API key from FiveHub dashboard (API Key section)
Config.ApiKey = GetConvar("fivehub:apiKey", "")

-- Optional: organization ID when user has multiple organizations
Config.OrganizationId = GetConvar("fivehub:organizationId", "")
