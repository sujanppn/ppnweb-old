/**** org coach role service ***/
(function (app) {
    app.factory('OrgRoleService', ['API', 'localStorageService', '$http', '$location', '$timeout',
    function (API, localStorageService, $http, $location, $timeout) {
        //var userToken = localStorageService.getUserToken();
        //var _orgId = localStorageService.getOrgId();
        //var _myUserId = localStorageService.userId;

        var service = {
            setCurrentOrg: function (orgId, config) {
                if (!orgId && orgId === '0') {
                    return;
                }
                config = config || {};
                config.Reload = config.Reload || true;
                config.RedirectUrl = config.RedirectUrl || (baseURL + '/admin-c#/home');

                var roleList = JSON.parse(localStorage['_Roles'])['ROLELIST'];
                var org = global.getMatchedPropertyByProperty(roleList, 'OrganizationId', orgId, null);

                localStorage['_OrgId'] = org['OrganizationId'];
                localStorage['_GoverningOrg'] = org['GoverningOrganization'];
                localStorage['_OrgTimezone'] = org['TimeZone'];
                localStorage['_OrgSeasonId'] = org['OrgSeasons'].length > 0 ? org['OrgSeasons'][0].SeasonId : 0;
                localStorage['_OrgSportsId'] = org['SportsId'];
                localStorage['_OrgSportsName'] = org['SportsLookupName'];
                localStorage['_IsParentOrg'] = selectedOrg['IsParentOrg'];
                localStorage['_OrgLogo'] = org['OrganiztionLogo'] || "";
                localStorage['_OrgTypeLookupName'] = org['OrgTypeLookupName'];

                $.get(baseURL + '/User/SetOrgRole/' + org['RoleName']).success(function (data) {
                    if (config.Reload) {
                        $timeout(function () { location.reload(); }, 199);
                    }
                    else {
                        config.RedirectUrl = config.RedirectUrl || (baseURL + '/admin-c#/home');
                        location.assign(config.RedirectUrl);
                        $timeout(function () { location.reload(); }, 199);
                    }
                });
            },
            checkPermissionByModule: function (moduleName) {
                var accessJson = [];
            },
            setUserSession: function (params) {
                return $.post(baseURL + "/User/SetUserSession", params);
            },
            getOrgActiveLicense: function (orgId) {
                return API.get("/License/OrganizationActiveLicense/" + orgId);
            },
            getPlayerActiveLicense: function () {
                return API.get("/License/PlayerActiveLicenseGet");
            },
            getCurrentUserRolesAndSetOrgRole: function (orgId, config) {
                var org = null;
                config = config || {};
                config.Reload = config.Reload || false;

                API.get('/organization/GetCurrentUserRoles').then(function (d) {
                    if (d.Data && d.Data['ROLELIST']) {
                        localStorage['_Roles'] = JSON.stringify(d.Data);
                    }
                    var rolelist = d.Data['ROLELIST'];
                    if (rolelist.length > 0) {
                        if (orgId && orgId !== '0') {
                            org = global.getMatchedPropertyByProperty(rolelist, 'OrganizationId', orgId, null);
                        } else {
                            org = global.getMatchedPropertyByProperty(rolelist, 'IsPrimary', true, null); //when organization created first time.
                        }
                    }
                    if (org !== null) {
                        $.get(baseURL + '/User/SetOrgRole/' + org['RoleName']).success(function (res) {
                            localStorage['_OrgId'] = org['OrganizationId'];
                            localStorage['_GoverningOrg'] = org['GoverningOrganization'];
                            localStorage['_OrgTimezone'] = org['TimeZone'];
                            localStorage['_OrgSeasonId'] = org['OrgSeasons'].length > 0 ? org['OrgSeasons'][0].SeasonId : 0;
                            localStorage['_OrgSportsId'] = org['SportsId'];
                            localStorage['_OrgSportsName'] = org['SportsLookupName'];
                            localStorage['_IsParentOrg'] = org['IsParentOrg'];
                            localStorage['_OrgLogo'] = org['OrganiztionLogo'] || "";
                            localStorage['_OrgTypeLookupName'] = org['OrgTypeLookupName'];
                            if (config.Reload) {
                                $timeout(function () {
                                    location.reload();
                                }, 1000);
                            }
                        });
                    }
                });
            },
        };
        return service;
    }]);
})(angular.module('AdminCoachModuleSPA'));