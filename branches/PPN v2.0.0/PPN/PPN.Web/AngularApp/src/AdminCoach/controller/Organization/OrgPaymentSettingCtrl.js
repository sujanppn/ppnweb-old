
(function (module) {
    module.controller('OrgPaymentSettingCtrl', ['$scope', 'API', '$rootScope', '$timeout', function ($scope, API, $rootScope, $timeout) {
        var _orgId = 0;
        var _seasonId = 0;
        if (localStorage._OrgId) {
            _orgId = localStorage._OrgId;
        }
        if (localStorage._OrgSeasonId) {
            _seasonId = localStorage._OrgSeasonId;
        };

        $scope._payment = {
            CreditCardFeesByInvitee: false,
            TransactionFeesByInvitee: false,
            EnableCashNCheque: false,
            EnablePaymentSystem: false
        };
        $scope.isMessage = false;

        $scope.creditCardFeestoUser = false;
        $scope.absorbRegFees = false;

        var getOrgPaymentSetting = function () {

            API.get('/organization/GetOrgPaymentSettings/' + _orgId).then(function (data) {

                $scope._payment = data.Data[0];
                if (!$scope._payment.EnablePaymentSystem) {
                    $scope.isMessage = true;
                }
            });

        };

        $scope.saveOrgPaymentSetting = function () {
            $scope._payment.OrganizationId = _orgId;
            API.post('/organization/SaveOrgPaymentSettings', $scope._payment).then(function (data) {
            });
        };

        $rootScope.getPaymentAndSetting = function () {
            getOrgPaymentSetting();
        };



    }]);

    module.controller('OrgReservationSettingCtrl', ['$scope', 'API', 'localStorageService', '$rootScope', 'PermissionService', '$timeout',
        function ($scope, API, localStorageService, $rootScope, PermissionService, $timeout) {

            var _orgId = localStorageService.getOrgId();
            $scope._reservationEnabled = false;
            $scope._userMustPayReservation = {
                Id: 0,
                Value: true,
                ShowFacilityInPulbicProfile: false
            };
            var _userMustPaySettingId = 0;

            var checkReservationEnableSetting = function () {
                //API.get("/Reservation/GetPPNSettings/" + _orgId).then(function (data) {
                //    if (data.Data) {
                //        $scope._reservationEnabled = data.Data["EnableStationReservation"];
                //    }
                //    else {
                //        $scope._reservationEnabled = false;
                //    }
                //});

                $scope._reservationEnabled = PermissionService.hasPermission("rentalreservation");
            };

            var getReservationPaymentOption = function () {
                var params = {
                    organizationId: _orgId,
                    settingName: "UserMustPayReservation"
                };
                API.getWithParams("/Reservation/GetOrganizationSettingValue", params).then(function (data) {
                    if (data.Data) {
                        $scope._userMustPayReservation.Id = data.Data["SettingId"];
                        $scope._userMustPayReservation.Value = data.Data["Value"];
                        $scope._userMustPayReservation.ShowFacilityInPulbicProfile = data.Data["ShowFacilityInPulbicProfile"];
                    }
                    else {
                        $scope._userMustPayReservation.Id = 0;
                        $scope._userMustPayReservation.Value = true;
                    }
                });
            };

            $scope.saveReservationSetting = function () {
                $timeout(function () {
                    var saveObj = {
                        OrganizationId: _orgId,
                        SettingId: $scope._userMustPayReservation.Id,
                        SettingName: "UserMustPayReservation",
                        Value: $scope._userMustPayReservation.Value,
                        ShowFacilityInPulbicProfile: $scope._userMustPayReservation.ShowFacilityInPulbicProfile
                    };
                    API.post('/Reservation/ReservationSettingUpdate', JSON.stringify(saveObj)).then(function (data) {

                    });
                }, 500);
            };

            $rootScope.getReservationSetting = function () {
                checkReservationEnableSetting();
                getReservationPaymentOption();
            };

        }]);

    module.controller('OrgMembershipSettingCtrl', ['$scope', 'API', 'localStorageService', '$rootScope', 'PermissionService', '$timeout',
        function ($scope, API, localStorageService, $rootScope, PermissionService, $timeout) {

            var _orgId = localStorageService.getOrgId();

            $scope.currentSetting = {
                EnableAutoPayment: false,
                OrganizationId: _orgId,
                EnableMultipleMembership:false
            };
            
            var getCurrentOrgMembershipSetting = function () {
                var model = {
                    OrganizationId: _orgId
                };
                API.getWithParams('/OrgMembership/OrgMembershipPaymentSettingGet', model).then(function (data) {
                    if (data && data['Data']) {
                        $scope.currentSetting.EnableAutoPayment = data['Data']["EnableAutoPayment"];
                        if (data['Data']["EnableMultipleMembership"] !== false) {
                            $scope.currentSetting.EnableMultipleMembership = true;
                        }
                    } else {
                        $scope.currentSetting.EnableAutoPayment = false;
                        $scope.currentSetting.EnableMultipleMembership = true;
                    }
                });
            }; getCurrentOrgMembershipSetting();

            $scope.saveMembershipSetting = function () {
                $timeout(function () {
                    API.post('/OrgMembership/OrgMembershipPaymentSettingUpdate', $scope.currentSetting).then(function (result) {
                        getCurrentOrgMembershipSetting();
                    });
                }, 800);
            };

        }]);


})(angular.module('AdminCoachModuleSPA'));