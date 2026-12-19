
(function (module) {

    module.controller('PlayerLicenseAllCtrl', PlayerLicenseAllCtrl);
    PlayerLicenseAllCtrl.$inject = ['$scope', 'API', '$compile', '$location'];
    function PlayerLicenseAllCtrl($scope, API, $compile, $location) {
        $scope.licenseAllViewObj = {
            ListLicense: [],
            OrgList: [],
            OrganizationId: 0,
            CurrentLicenseId: 0,
            isSet: false,
        };
        $scope.cancelLicense = cancelLicense;
        $scope.changeOrganization = changeOrganization;
        $scope.OrganizationChangeSliderCloseBtn = OrganizationChangeSliderCloseBtn;
        $scope.saveChangedOrg = saveChangedOrg;
        $scope.openLicenseAddSlider = openLicenseAddSlider;
        function openLicenseAddSlider() {
            $scope.$broadcast('openLicenseAddSlider', {}, getListOfLicense);
        };
        function saveChangedOrg() {
            var saveToObj = {};
            saveToObj.OrganizationId = $scope.licenseAllViewObj.OrganizationId;
            saveToObj.PlayerLicenseId = $scope.licenseAllViewObj.CurrentLicenseId;
            if (!saveToObj.OrganizationId)
                return;
            var confirmMsg = '';
            if ($scope.licenseAllViewObj.isSet) {
                confirmMsg = 'Are you sure want to set organization?'
            } else {
                confirmMsg = 'Are you sure want to change organization?'
            }

            if (confirm(confirmMsg)) {
                API.post("/License/LinkLicenseToOrganization", saveToObj).then(ChangeOrganizationCompleted);
            }
        };
        function ChangeOrganizationCompleted(result) {
            getListOfLicense();
            global.slideModalShow('#OrganizationChangeSlider', '.page-header', 'S');
        };

        function getOrgList() {
            API.get("/Invitation/getmyorganizations", false).then(getMyOrganizationsLoadCompleted);
        }; getOrgList();
        function getMyOrganizationsLoadCompleted(result) {
            $scope.licenseAllViewObj.OrgList = result.Data;
        };

        function changeOrganization(item, isSet) {
            $scope.licenseAllViewObj.OrganizationId = 0;
            if (isSet == 'set') {
                $scope.licenseAllViewObj.isSet = true;
            } else {
                $scope.licenseAllViewObj.isSet = false;
            }
            $scope.licenseAllViewObj.CurrentLicenseId = item.LicenseId;
            global.slideModalShow('#OrganizationChangeSlider', '.page-header', 'S');
        };

        function OrganizationChangeSliderCloseBtn() {
            global.slideModalShow('#OrganizationChangeSlider', '.page-header', 'S');
        }

        function getListOfLicense() {
            API.get('/License/PlayerLicenseGet').then(playerLicenseGetCompleted, PlayerLicenseGetFailed);
        }; getListOfLicense();

        function playerLicenseGetCompleted(result) {
            $scope.licenseAllViewObj.ListLicense = [];
            if (result && result.Data) {
                $scope.licenseAllViewObj.ListLicense = result.Data;
            }
        };
        function PlayerLicenseGetFailed(result) {
        };
        function cancelLicense(licenseId) {
            if (confirm('Are you sure want to cancel?')) {
                API.get('/License/CancelLicense/' + licenseId, { ShowLoader: true }).then(playerLicenseForOrgRemoveCompleted, playerLicenseForOrgRemoveFailed);
            }
        };

        function playerLicenseForOrgRemoveCompleted(result) {
            getListOfLicense();
        };
        function playerLicenseForOrgRemoveFailed() {
        }
    }

})(angular.module('PlayerModuleSPA'));