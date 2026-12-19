
(function () {

    var module = angular.module('AuthServices', ['CommonModule']);

    module.factory('Auth', ['$rootScope', '$q', 'API', function ($rootScope, $q, API) {

        var auth = {};
        var storage = localStorage;

        var userRoles = ["org_admin", "org_executive", "coach", "player"];

        var myPermissions = [{
                "LicenseModuleId": 1,
                "LicenseModuleLookup": "playerregistration"
            }, {
                "LicenseModuleId": 2,
                "LicenseModuleLookup": "coachregistration"
            }, {
                "LicenseModuleId": 3,
                "LicenseModuleLookup": "calendar"
            }, {
                "LicenseModuleId": 4,
                "LicenseModuleLookup": "admin"
            }, {
                "LicenseModuleId": 5,
                "LicenseModuleLookup": "teammanagement"
            }, {
                "LicenseModuleId": 6,
                "LicenseModuleLookup": "gamemanagement"
            }, {
                "LicenseModuleId": 7,
                "LicenseModuleLookup": "messagenotification"
            }, {
                "LicenseModuleId": 8,
                "LicenseModuleLookup": "accountsettings"
            }, {
                "LicenseModuleId": 13,
                "LicenseModuleLookup": "reports"
            }
        ];

        var activeLicenseObj = null;

        storage['_UserId'] = (storage['_UserId'] && storage['_UserId'] !== '0') ? parseInt(storage['_UserId']) : "";
        storage['_UserType'] = (storage['_UserType']) ? storage['_UserType'].toLowerCase() : ""; // coach or player
        storage['_OrgId'] = (storage['_OrgId'] && storage['_OrgId'] !== '0') ? parseInt(storage['_OrgId']) : "";

        var isCoach = (storage['_UserType'] === 'coach');
        if (isCoach) {
            var roleList = JSON.parse(storage['_Roles'])['ROLELIST'];
            if (storage['_OrgId']) {
                storage['_CurrentRoleName'] = global.getMatchedPropertyByProperty(roleList, 'OrganizationId', storage['_OrgId'], "RoleName");
            }
        }
        
        if (storage['_CurrentRoleName'] === 'org_admin') {
            storage['_IsAdmin'] = true;
        }
        else {
            storage['_IsAdmin'] = false;
        }

        auth.checkPermissionForView = function (view) {
            if (!view.requiresAuthentication) {
                return true;
            }

            return userHasPermissionForView(view);
        };

        var userHasPermissionForView = function (view) {

            if (!view.permissions || !view.permissions.length) {
                return true;
            }

            return auth.userHasPermission(view.permissions);
        };
        
        auth.userHasPermission = function (permissions) {            
            var found = 0;
            angular.forEach(permissions, function (permission, index) {                
                if (myPermissions[permission]) {
                    found += 1;
                    return;
                }
            });
            
            return (found === permissions.length);
        };

        auth.isLoggedIn = function () {
            return storage['_Token'] ? true : false;
        };

        auth.activeLicense = function () {            
            return activeLicenseObj;
        }

        return auth;
    }]);

    module.directive('permission', ['Auth', function (Auth) {
        return {
            restrict: 'A',
            scope: {
                permission: '='
            },

            link: function (scope, elem, attrs) {

                if (Auth.userHasPermission(scope.permission)) {
                    elem.show();
                } else {
                    elem.hide();
                }

                //scope.$watch(Auth.isLoggedIn, function () {

                //    if (Auth.userHasPermission(scope.permission)) {
                //        elem.show();
                //    } else {
                //        elem.hide();
                //    }
                //});
            }
        }
    }]);


})();