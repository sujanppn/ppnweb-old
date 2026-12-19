
(function (module) {

    module.controller('LicenseDetailCtrl', ['$scope', 'API', '$compile', '$location', '$timeout', 'CommonLookupService', 'dialogService', 'OrgLicenseService',
        function ($scope, API, $compile, $location, $timeout, CommonLookupService, dialogService, OrgLicenseService) {

        document.title = 'License Details';
        var _orgId = 0;
        $scope._orgName = "";
        if (localStorage._OrgId && localStorage._OrgId !== '0') {
            _orgId = parseInt(localStorage._OrgId);
            $scope._orgName = global.getMatchedPropertyByProperty(JSON.parse(localStorage._Roles).ROLELIST, "OrganizationId", _orgId, "OrganizationName");
        }

        $scope._licenseData = {};
        $scope._licenseDetail = {
            LicenseExpireDate: '',
            ExpireAfterDays: '',
            IsExpiredLicense: false
        };
        $scope.goToLicensePaymentSlider = goToLicensePaymentSlider;

        function fn_DateCompare(DateA, DateB) {
            var a = new Date(DateA);
            var b = new Date(DateB);
            var msDateA = Date.UTC(a.getFullYear(), a.getMonth() + 1, a.getDate());
            var msDateB = Date.UTC(b.getFullYear(), b.getMonth() + 1, b.getDate());

            if (parseFloat(msDateA) < parseFloat(msDateB))
                return -1;  // lt
            else if (parseFloat(msDateA) == parseFloat(msDateB))
                return 0;  // eq
            else if (parseFloat(msDateA) > parseFloat(msDateB))
                return 1;  // gt
            else
                return null;  // error
        };

        var getCurrentOrgLicense = function () {
            API.getWithParams("/License/OrganizationActiveLicense/" + _orgId).then(function (data) {
                if (data && data.Data) {
                    var data = data.Data;
                   // console.log(data);
                    if (data) {
                        $scope._licenseData = data;
                    } else {
                        $scope.goToLicenseSetup();
                    }

                    if (!data.LicenseTypeName || data.LicenseTypeName == '') {
                        $scope.goToLicenseSetup();
                    }
                } else {
                    $scope.goToLicenseSetup();
                }
            });
        };

        if (!_orgId) {
            location.assign(baseURL + "/admin-c#/orgsetupwizard");
            return;
        } else {
            getCurrentOrgLicense();
        }

        $scope.openSendMessageSlider = function () {
            $scope.$broadcast('openSendMessageForEnterpriseLicense', {});
        }


        $scope.goToLicenseSetup = function () {
            location.assign(baseURL + "/admin-c#/licenseWizardSetup");
        };

        function goToLicensePaymentSlider() {
            location.assign(baseURL + "/admin-c#/billing");
        };

        $scope.cancelOrgLicense = function (orgLicenseId) {
            if (!orgLicenseId || orgLicenseId === "0") {
                alert("License not found.");
                return;
            }
            dialogService.showDialog("Confirm Cancellation", "Do you cancel the license? This is not reversible.").then(function (res) {
                API.delete("/License/CancelOrgLicense/" + orgLicenseId, { DefaultSuccessMessage: "License has been cancelled." }).then(function (data) {

                    $timeout(function () {
                        // recall license API and reset localStorage
                        OrgLicenseService.orgLicenseReload({ Reload: true });
                    }, 999);

                });
            });
        }


        global.sliderResize();

    }]);

})(angular.module('AdminCoachModuleSPA'));