(function (module) {

    module.controller('MvBillingAddressCtrl', ['$scope', '$routeParams', 'API', '$compile', '$location', '$timeout', '$filter', 'CommonLookupService', 'sharedDataService', function ($scope, $routeParams, API, $compile, $location, $timeout, $filter, CommonLookupService, sharedDataService) {

        setTimeout(function () {
            try {
                PPN.setToolbarTitle("Add New Billing Address");
            } catch (e) {
            }
        }, 100);
        //Address section
        $scope._newAddress = {
            AddressId: 0,
            StreetNumber: '',
            StreetAddress: '',
            ApartmentSuite: '',
            City: '',
            StateProvince: '',
            ZipPostalCode: '',
            Country: '',
            AddressTypeId: '',
            AddressType: '',
            FirstName: "",
            LastName: "",
            PhoneNumber: "",
            Email: "",
            OrganizationId: 0
        };
        var isBillingAddress = '';

        $scope.countryList = [];
        $scope.stateList = [];
        $scope.addressTypeList = [];
        $scope.addressList = [];

        var getCountryList = function () {
            API.get("/Values/GetCountry").then(function (data) {
                $scope.countryList = data;
                $scope._newAddress.Country = ($scope.countryList.length > 0) ? $scope.countryList[0].Id : '';
                $scope.onSelectedCountryChange($scope._newAddress.Country);
            });
        }

        $scope.onSelectedCountryChange = function (countryId) {
            if (!countryId) {
                return;
            }
            API.get("/Values/GetState/" + countryId).then(function (data) {
                $scope.stateList = data;
                $scope._newAddress.StateProvince = ($scope.stateList.length > 0) ? $scope.stateList[0].Id : '';
            });
        }

        var getAddressList = function (init) {
            API.get("/Profile/GetBillingAddress").then(function (data) {
                $scope.addressList = data.Data;
                $scope.addressList.push({ Id: -1, Value: "Add New Address" });
                if ($scope.addressList.length === 1) {
                    //  global.slideModalShow('#addressSlider', '.page-header', 'M');
                }
                if (init) {
                    $scope.cc.BillingAddressId = $scope.addressList[0].Id;
                }
            });
        }

        var getAddressTypeList = function () {
            API.get("/Values/GetAddressType").then(function (data) {
                $scope.addressTypeList = data;
                var tempAddressId = global.getMatchedPropertyByProperty($scope.addressTypeList, 'Value', 'Billing', 'Id');
                $scope._newAddress.AddressTypeId = (tempAddressId) ? tempAddressId : '';
            });
        }

        getCountryList();
        getAddressTypeList();

        $scope._saveAddress = function () {

            if ($scope._newAddress.PhoneNumber) {
                $scope._newAddress.PhoneNumber = global.removeSpecialCharsFromNumber($scope._newAddress.PhoneNumber);
            }
            API.post("/Profile/SaveUserAddress", JSON.stringify($scope._newAddress)).then(function (data) {
                getAddressList(false);

                var paymentData = sharedDataService.getData();
                paymentData.BillingAddressId = data.Data;

                sharedDataService.setData(paymentData);
                window.history.back();
            });
        }


        $scope.goToPaymentPage = function () {
            //when('/event/signup/:eventMetaId/:autoSingVal/:willPayByCash/:multipleEvents/:attendeesTotalFee', {
            //    templateUrl: baseURL + '/MobileViewAngularApp/src/MobileView/views/MvEventPayment.html?v=' + mv
            //})

            if ($routeParams.billingAddressLenght > 0) {
                $location.path('/event/signup/' + $routeParams.eventMetaId + '/' + $routeParams.autoSingVal + '/' + $routeParams.willPayByCash + '/' + $routeParams.multipleEvents + '/' + $routeParams.attendeesTotalFee);
            } else {
                $location.path('/eventdetail/' + $routeParams.eventMetaId);
            }
        };

        $scope.goToPaymentPageBack = function () {

            $location.path('/event/signup/' + $routeParams.eventMetaId + '/' + $routeParams.autoSingVal + '/' + $routeParams.willPayByCash + '/' + $routeParams.multipleEvents + '/' + $routeParams.attendeesTotalFee);

        };

    }]);

})(angular.module('MobileViewModule'));