
(function (module) {
    module.controller("MessageForEnterpriseLicenseCtrl", ['$scope', 'API', '$location', function ($scope, API, $location) {

        var _orgId = 0, _orgName = "";;
        if (localStorage._OrgId && localStorage._OrgId !== '0') {
            _orgId = parseInt(localStorage._OrgId);
            try {
                _orgName = JSON.parse(localStorage._Roles).ROLELIST.filter(function (org) { return org.OrganizationId == localStorage._OrgId })[0].OrganizationName;
            } catch (e) {

            }
        }

        $scope.showErrorMsg = false;
        $scope.contactForm = {
            OrganizationId: _orgId,
            OrganizationName: _orgName,
            Name: "",
            ContactNumber: "",
            Message: ""
        };

        $scope.$on('openSendMessageForEnterpriseLicense', function (event, data) {
            $scope.showErrorMsg = false;
            global.slideModalShow('#MessageForEnterpriseLicenseSlider', '.page-header', 'S');
        });

        $scope.sendMessageToPPNAdmin = function () {
            if (!$scope.contactForm.Name || !$scope.contactForm.ContactNumber || !$scope.contactForm.Message) {
                $scope.showErrorMsg = true;
                return;
            }
            else {
                $scope.showErrorMsg = false;
            }
            return;
            API.post("/License/ContactPPNAdmin", JSON.stringify($scope.contactForm)).then(function (data) {

            });
        };

        $scope.MessageForEnterpriseLicenseSliderCompExp = function () {
            global.slideModalMinMax('#MessageForEnterpriseLicenseSlider', '.page-header', 'S');
        };

        $scope.MessageForEnterpriseLicenseSliderCloseBtn = function () {
            global.slideModalShow('#MessageForEnterpriseLicenseSlider', '.page-header', 'S');
        }

    }]);
})(angular.module('AdminCoachModuleSPA'));
