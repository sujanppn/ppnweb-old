
(function (module) {

    module.controller('LicenseDetailCtrl', ['$scope', 'API', '$compile', '$location', '$timeout', 'CommonLookupService', 'dialogService', 'OrgLicenseService','$window',
        function ($scope, API, $compile, $location, $timeout, CommonLookupService, dialogService, OrgLicenseService, $window) {

            document.title = 'License Details';
            var _orgId = 0;
            $scope._orgName = "";
            $scope.selectedCoachNameTeamLicense = "";
            $scope.selectedCoachTeamLicenseNumber = "";

            $scope.selectedCoachIdTeamLicense = localStorage._UserId;
            $scope.selectedCoachIdTeamLicenseFromList = 0;
            $scope._generateBillTo = "generateBillToSelf";
            $scope._numberOfTeamLicense = 1;
            $scope._minTeamLicensePerCoach = 1;

           // $scope.CurrentNumberOfTeamLicense = 3;
            $scope._minTeamLicensePerCoachOwner = 0;
            $scope._minTeamLicensePerCoachOther = 0;


            
            $scope.generateBillSwitch = function (val) {
                $scope._numberOfTeamLicense = "";
                $scope.selectedCoachIdTeamLicense = "";
                if (val == "self") {
                    $scope.selectedCoachIdTeamLicense = localStorage._UserId;
                    $scope._minTeamLicensePerCoach = $scope._minTeamLicensePerCoachOwner;
                    $scope._numberOfTeamLicense = $scope._minTeamLicensePerCoachOwner;
                }
                else if (val == "other") {
                    $scope.selectedCoachIdTeamLicense = $scope.selectedCoachIdTeamLicenseFromList;
                    $scope._minTeamLicensePerCoach = $scope._minTeamLicensePerCoachOther;
                    $scope._numberOfTeamLicense = $scope._minTeamLicensePerCoach;

                }
                else { return; }
            }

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
                            $scope._numberOfTeamLicense = $scope._licenseData.NumberOfTeamLicense;
                            $scope._minTeamLicensePerCoach = $scope._licenseData.NumberOfTeamLicense;
                            $scope._minTeamLicensePerCoachOwner = $scope._licenseData.NumberOfTeamLicense;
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


            //For CoachesWithCCListSlider

            $scope._listOfcoachesWithCC = [];

            $scope._getCoachListSlider = function () {

                API.getWithParams("/organization/GetAdminCoachWhoHaveCC" + "?orgId="+ _orgId).then(function (data) {
                    if (data) {
                        var response = data;
                        $scope._listOfcoachesWithCC = response;
                        
                    } else {
                        console.log("No records");
                    }
                    global.slideModalShow('#coachesWithCCInfoSlider', '.page-header', 'M');
                    $('#coachesWithCCInfoSlider.popupSlide').attr('size', '');
                });                
            };

            $scope.coachesWithCCInfoSliderCloseBt = function () {
                global.slideModalShow('#coachesWithCCInfoSlider', '.page-header', 'M');
                $('#coachesWithCCInfoSlider.popupSlide').removeAttr('size');
            };

            $scope.coachesWithCCInfoSliderCompExp = function () {
                global.slideModalMinMax('#coachesWithCCInfoSlider', '.page-header', 'M');
            };


            $scope.assignTeamToCoach = function (item) {
                
                $scope.selectedCoachNameTeamLicense = item.FullName;
                $scope.selectedCoachTeamLicenseNumber = item.CurrentNumberOfTeamLicense;
                $scope._minTeamLicensePerCoachOther = item.CurrentNumberOfTeamLicense;;
                
                $scope.selectedCoachIdTeamLicenseFromList = item.UserId;
                $scope._numberOfTeamLicense = $scope.selectedCoachTeamLicenseNumber;
                $scope.generateBillSwitch('other');
                $scope.coachesWithCCInfoSliderCloseBt();
            };

            $scope._updateTeamLicense = function () {
                var model = {};
                model.NumberOfTeamLicense = $scope._numberOfTeamLicense;
                model.OrganizationId = _orgId;
                model.CoachUserId = $scope.selectedCoachIdTeamLicense;
                API.post('/organization/AssignTeamLicenseToCoach', model).then(function (data) {

                    if (!data.IsError) {
                        setTimeout(function () {
                            $window.location.reload();
                        }, 2000);
                    }
                });
            };

            $scope.teamLicenseNumUpdate = function (val) {
                $scope._numberOfTeamLicense = val;
                
            }

            //Check owner of org
            $scope.isOwnerToChangeOwnership = false;
            var roleList = JSON.parse(localStorage['_Roles'])['ROLELIST'];
            var curOrg = global.getMatchedPropertyByProperty(roleList, 'OrganizationId', _orgId, null);
            $scope.isOwnerToChangeOwnership = (curOrg && curOrg["IsOrganizationOwner"] );


            global.sliderResize();

        }]);

})(angular.module('AdminCoachModuleSPA'));