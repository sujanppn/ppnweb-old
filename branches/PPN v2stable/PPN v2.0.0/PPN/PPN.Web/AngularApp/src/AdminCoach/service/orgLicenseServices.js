/**** org coach role service ***/
(function (app) {
    app.factory('OrgLicenseService', ['API', '$http', '$location', '$timeout',
    function (API, $http, $location, $timeout) {

        var serviceLicense = {
            hideShowIsTrailLicenseNotification: function (orgId) {
                if (orgId && orgId == '0') {
                    return;
                }
                //get current active license of organization
                API.getWithParams("/License/OrganizationActiveLicense/" + orgId).then(function (data) {
                    if (data && data.Data) {
                        var data = data.Data;
                        if (data) {
                            //for bloack bar upgrade link in header section
                            if (data.IsTrial || data.LicenseTypeLookUpName == 'basic' || data.LicenseTypeLookUpName == 'Basic') {
                                $('#upgradeLicenseShowHide').show();
                            } else {
                                $('#upgradeLicenseShowHide').hide();
                            }
                            //for yello notification of trial in the app section
                            if (data.IsTrial) {
                                $('.ppn-float-notification-wrapper').show();
                            } else {
                                $('.ppn-float-notification-wrapper').hide();
                            }
                        }
                    }
                });
            },

            setUserSession: function (params) {
                return $.post(baseURL + "/User/SetUserSession", params);
            },
            getOrgActiveLicense: function (orgId) {
                return API.get("/License/OrganizationActiveLicense/" + orgId + "/true");
            },
            getPlayerActiveLicense: function () {
                return API.get("/License/PlayerActiveLicenseGet");
            },

            orgLicenseReload: function (config) {

                config = config || {};
                config.Reload = config.Reload || false;
                var selectedOrgId = localStorage._OrgId;
                var roleList = JSON.parse(localStorage['_Roles'])['ROLELIST'];
                var org = global.getMatchedPropertyByProperty(roleList, 'OrganizationId', selectedOrgId, null);

                if (selectedOrgId && selectedOrgId !== "0")
                {
                    this.getOrgActiveLicense(selectedOrgId).then(function (res) {
                        res = res.Data;
                        var input = {};
                        if (res && res["LicenseTypeLookUpName"]) {
                            var packageString = global.convertPackagesToString(res["LicensePackage"]);
                            localStorage._LicenseType = res["LicenseTypeLookUpName"];
                            localStorage._Packages = packageString;
                            input = {
                                LicenseType: res["LicenseTypeLookUpName"],
                                RoleName: org.RoleName || "NotSet",
                                Packages: packageString
                            };
                        }
                        else {
                            localStorage._LicenseType = "";
                            localStorage._Packages = "";
                            input = {
                                LicenseType: "",
                                RoleName: org.RoleName,
                                Packages: ""
                            };
                        }
                        $.post(baseURL + "/User/SetUserSession", input).then(function (r) {
                            if (config.Reload) {
                                setTimeout(function () { location.reload(); }, 500);
                            }
                        });
                    });
                }
            },

            getPrimaryCreditCard: function (cardList) {
                if (cardList && cardList.length) {
                    return global.getMatchedPropertyByProperty(cardList, "IsPrimary", true) || cardList[0];
                }
                else {
                    return null;
                }
            }

        };
        return serviceLicense;
    }]);
})(angular.module('AdminCoachModuleSPA'));