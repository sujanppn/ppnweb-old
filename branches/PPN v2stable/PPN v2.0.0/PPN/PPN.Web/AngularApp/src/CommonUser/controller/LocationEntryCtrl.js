
(function (module) {

    module.controller('LocationEntryCtrl', ['$scope', '$compile', 'API', '$http', 'blockUI', '$window', 'inform', '$timeout', '$location','localStorageService',
    function ($scope, $compile, API, $http, blockUI, $window, inform, $timeout, $location, localStorageService) {

        var _orgId = localStorageService.getOrgId();
        var _currentOrg = localStorageService.getCurrentOrg();
        var _currentOrgTimezone = _currentOrg ? _currentOrg.TimeZone : "";

        var redirect = '/location';
        var init = function () {

            $scope.location = {
                OrganizationId: 0,
                LocationName: '',
                //Latitude: 0.0,
                //Longitude: 0.0,
                Street1: "", // Address1
                Street2: "", // Address2
                City: "",
                StateId: 0,
                CountryId: '',
                ZipCode: "",
                Notes: '',
                Url: '',
                OpeningHour: "08:00 AM",
                ClosingHour: "08:00 PM",
                TimeZone: _currentOrgTimezone,
                AllowStation: true,
                FeePerThirtyMinutes: null,
                FeePerDay: null
            };

        };
        init();
        var fromCalledControllerData = {};
        var locationCallback = null;

        //$scope._reservationEnabled = false;
        //global.getOrgReservationEnableFlag().done(function (res) {
        //    var rolelist = res.data.ROLELIST;
        //    var currentOrg = global.getMatchedPropertyByProperty(rolelist, 'OrganizationId', parseInt(localStorage['_OrgId']), null);
        //    var enableReservation = currentOrg ? currentOrg.EnableStationReservation : 0;
        //    if (enableReservation && enableReservation !== '0') {
        //        $scope._reservationEnabled = true;
        //    }
        //});

        $scope._timezonList = [];
        var getTimezoneList = function () {
            API.get("/CommonLookup/GetGeneralLookupJSON/PPNTIMEZONE").then(function (data) {
                if (data && data.PPNTIMEZONE) {
                    $scope._timezonList = data["PPNTIMEZONE"];
                }
            });
        }
        

        $scope.$on('openLocationEntrySlider', function (event, data, callback) {
            locationCallback = null;
            locationCallback = callback;
            init();
            fromCalledControllerData = data;
            getCountries(true);
            getTimezoneList();
            global.slideModalShow('#addLocationSlider', '.page-header', 'S', { "z-index": "10010" });

        });

        var getLocationByLocationId = function (id) {

            API.get("/Location/GetLocationByLocationId/" + id).then(function (data) {
                $scope.location = data.Data;
                $scope.OnCountryChange(false);
            }, function (e) {
                console.log(e);
            });

        };

        $scope.$on('openEditLocationEntrySlider', function (event, data) {

            getLocationByLocationId(data.locationId);
            fromCalledControllerData.isOpenLocationSetup = true;
            getCountries();
            getTimezoneList();
            global.slideModalShow('#addLocationSlider', '.page-header', 'S', { "z-index": "10010" });

        });

        $scope._countryList = [];
        $scope._countryStateList = [];

        var getCountries = function (isInit) {

            API.get("/Values/GetCountry").then(function (data) {
                $scope._countryList = data;
                if (isInit) {
                    $scope.location.CountryId = $scope._countryList[0].Id;
                    $scope.OnCountryChange(true);
                }
            });
        };
        //getCountries();

        $scope.OnCountryChange = function (isInit) {

            if (!$scope.location.CountryId) {
                return;
            }
            API.get("/Values/GetState/" + $scope.location.CountryId).then(function (data) {
                $scope._countryStateList = data;
                if (isInit) {
                    $scope.location.StateId = ($scope._countryStateList.length > 0) ? $scope._countryStateList[0].Id : '';
                }
            });
        };

        $scope.saveLocation = function () {

            $scope.location.OrganizationId = _orgId;

            $scope.location.StateId = $scope.location.StateId ? $scope.location.StateId : null;
            $scope.location.CountryId = $scope.location.CountryId ? $scope.location.CountryId : null;
            $scope.location.City = $scope.location.City ? $scope.location.City : null;

            API.post('/Location/SaveLocation', JSON.stringify($scope.location)).then(function (data) {

                //use callback to update parent scope's data
                if (locationCallback) {
                    locationCallback(data.Data);
                }
                else {
                    if (fromCalledControllerData != null && fromCalledControllerData.isOpenLocationSetup == true) {
                        $scope.$parent.getListOfLocation();
                        $location.url(redirect);
                    }
                    if (fromCalledControllerData == null || fromCalledControllerData.isOpenLocationSetup != true) {

                        $("#evtLocation").data("kendoDropDownList").dataSource.read();
                    }
                }

                global.slideModalShow('#addLocationSlider', '.page-header', 'S', { "z-index": "10010" });
                $('#addLocationSlider.popupSlide').removeAttr('size');

                init();
            });

        };

        $scope.addLocationSliderCloseBtn = function () {

            if (fromCalledControllerData != null && fromCalledControllerData.isOpenLocationSetup == true) {
                $location.url(redirect);
            }

            global.slideModalShow('#addLocationSlider', '.page-header', 'S', { "z-index": "10010" });
            $('#historyContractDocListSlider.popupSlide').removeAttr('size');

        };

        $scope.addLocationSliderCompExp = function () {
            global.slideModalShow('#addLocationSlider', '.page-header', 'S', { "z-index": "10010" });
        };

        $scope.addLocationSliderCompExp = function () {

            global.slideModalMinMax('#addLocationSlider', '.page-header', 'S');
        };

    }]);


})(angular.module('LocationModule', []));