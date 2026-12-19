
(function (module) {

    module.controller('PlayerLicenseAddCtrl', PlayerLicenseAddCtrl);

    PlayerLicenseAddCtrl.$inject = ['$scope', 'API', '$compile', '$location', '$timeout', 'CommonLookupService'];

    function PlayerLicenseAddCtrl($scope, API, $compile, $location, $timeout, CommonLookupService) {

        $scope._licenseViewObj = {
            LicenseType: [],
            LicenseEffectiveFromDate: '',
            TotalLicenseFee: 0.00,
            OrgList: [],
            TotalPeriodInMonth: 1,
            EffectiveFromDate: moment(new Date().toString()).format('MM/DD/YYYY'),
            EffectiveToDate: moment(new Date().toString()).add(1, 'year').format('MM/DD/YYYY'),
            OrganizationId: 0,
            isCreditCardNumberValid: false,
            chkTermsPolicies: false
        };

        $scope._paymentSuccesDetail = {};
        $scope._licenseViewObj.TotalPeriodInMonth = 1;
        $scope._licenseViewObj.LicenseEffectiveFromDate = moment(new Date().toString()).format('MM/DD/YYYY');
        $scope.setNetAmount = setNetAmount;
        $scope.processed = processed;
        var callBackFunction = null;

        function licenseTypeGet() {
            var stringUserType = 'Player';
            API.get('/License/GetLicenseType/' + stringUserType).then(licenseTypeLoadCompleted, licenseTypeLoadFailed);
        }; licenseTypeGet()

        function licenseTypeLoadCompleted(result) {
            if (result && result.Data) {
                angular.forEach(result.Data, function (item, key) {
                    if (item.LookupName == 'playerlicense') {
                        $scope._licenseViewObj.LicenseType.push(item);
                    }
                })
                if ($scope._licenseViewObj.TotalPeriodInMonth == 1) {
                    if ($scope._licenseViewObj.LicenseType.length > 0) {
                        $scope._licenseViewObj.TotalLicenseFee = $scope._licenseViewObj.LicenseType[0].IntroductoryMonthlyFee;
                    }
                }
            }
        };
        function licenseTypeLoadFailed(data) {
        };

        $scope.$on('openLicenseAddSlider', openLicenseAddSlider);

        function openLicenseAddSlider(event, parms, callBack) {
            $scope._licenseViewObj.OrganizationId = 0;
            $scope._licenseViewObj.TotalPeriodInMonth = 1;
            if ($scope._licenseViewObj.LicenseType.length > 0) {
                $scope._licenseViewObj.TotalLicenseFee = $scope._licenseViewObj.LicenseType[0].IntroductoryMonthlyFee;
            }
            global.slideModalShow('#PlayerLicenseAddSlider', '.page-header', 'M');
            callBackFunction = callBack;
        };

        $scope.PlayerLicenseAddSliderCloseBtn = PlayerLicenseAddSliderCloseBtn;
        $scope.PlayerLicenseAddSliderCompExp = PlayerLicenseAddSliderCompExp;
        function PlayerLicenseAddSliderCloseBtn() {
            global.slideModalShow('#PlayerLicenseAddSlider', '.page-header', 'M');
        };
        function PlayerLicenseAddSliderCompExp() {
            global.slideModalMinMax('#PlayerLicenseAddSlider', '.page-header', 'M');
        }

        function setNetAmount() {
            if ($scope._licenseViewObj.TotalPeriodInMonth == 1) {
                if ($scope._licenseViewObj.LicenseType.length > 0) {
                    $scope._licenseViewObj.TotalLicenseFee = $scope._licenseViewObj.LicenseType[0].IntroductoryMonthlyFee;
                }
            }
            if ($scope._licenseViewObj.TotalPeriodInMonth == 12) {
                if ($scope._licenseViewObj.LicenseType.length > 0) {
                    $scope._licenseViewObj.TotalLicenseFee = $scope._licenseViewObj.LicenseType[0].IntroductoryYearlyFee;
                }
            }
        };

        function getOrgList() {
            API.get("/Invitation/getmyorganizations", false).then(getMyOrganizationsLoadCompleted, getMyOrganizationsLoadFailed);
        }; getOrgList();

        function getMyOrganizationsLoadCompleted(result) {
            $scope._licenseViewObj.OrgList = result.Data;
        };

        function getMyOrganizationsLoadFailed() {
        };



        function processed() {
            //if (!$scope._licenseViewObj.OrganizationId && $scope._licenseViewObj.OrganizationId == '0') {
            //    alert('Select organization first.');
            //    return;
            //}
            init();
            getAddressList(true);
            $scope.cc.TotalAmount = $scope._licenseViewObj.TotalLicenseFee;
            $timeout(function () {
                global.slideModalShow('#PlayerLicenseCreditCardInfoSlider', '.page-header', 'S');
            }, 100);
        };

        $scope.PlayerLicenseCreditCardInfoSliderCloseBtn = PlayerLicenseCreditCardInfoSliderCloseBtn;
        $scope.PlayerLicenseCreditCardInfoSliderCompExp = PlayerLicenseCreditCardInfoSliderCompExp;
        function PlayerLicenseCreditCardInfoSliderCloseBtn() {
            global.slideModalShow('#PlayerLicenseCreditCardInfoSlider', '.page-header', 'S');
        };
        function PlayerLicenseCreditCardInfoSliderCompExp() {
            global.slideModalMinMax('#PlayerLicenseCreditCardInfoSlider', '.page-header', 'S');
        };

        //credit card
        $scope.payAndSaveLicense = payAndSaveLicense;
        $scope.cc = {};
        function init() {
            $scope.cc = {
                CreditCardNumber: "",
                CardExpirationMonth: "",
                CardExpirationYear: "",
                CardName: "",
                CardCvv2: "",
                TotalAmount: "",
                BillingAddressId: ""
            };
        };
        $scope.validYearLookupForCC = CommonLookupService.validYearLookupForCreditCard();
        $timeout(function () {
            init();
        }, 1000);

        function payAndSaveLicense() {
            var saveToObj = {};
            if (!$scope._licenseViewObj.chkTermsPolicies) {
                alert('Please accept terms & policies');
                return;
            }
            saveToObj.LicenseTypeId = $scope._licenseViewObj.LicenseType[0].LicenseTypeId;
            saveToObj.PaymentFrequency = ($scope._licenseViewObj.TotalPeriodInMonth == 12) ? 'Yearly' : 'Monthly';
            saveToObj.ForOrganizationId = $scope._licenseViewObj.OrganizationId;
            saveToObj.IsTrial = false;

            saveToObj.LicenseAmount = ($scope.cc.TotalAmount > 0) ? $scope.cc.TotalAmount : 0;
            saveToObj.CardHolderName = $scope.cc.CardName;
            saveToObj.BillingAddressId = $scope.cc.BillingAddressId;
            saveToObj.CardNumber = ($scope._licenseViewObj.isCreditCardNumberValid) ? $scope.cc.CreditCardNumber : "";
            saveToObj.CardCvv2 = $scope.cc.CardCvv2;
            saveToObj.CardExpirationMonth = $scope.cc.CardExpirationMonth;
            saveToObj.CardExpirationYear = $scope.cc.CardExpirationYear;
            saveToObj.LicenseTypeName = $scope._licenseViewObj.LicenseType[0].LicenseTypeName;
            if (confirm('Do you want to continue?')) {
                API.post('/License/PlayerLicenseAdd/', saveToObj).then(playerLicenseAddCompleted, playerLicenseAddFailed);
            }
        };

        function playerLicenseAddCompleted(result) {
            if (result && result.Data) {
                $scope._paymentSuccesDetail = result.Data;
                global.slideModalShow('#LicensePaymentSuccessSlider', '.page-header', 'S');
            }
            if (callBackFunction) {
                callBackFunction();
            }
            //location.assign(baseURL + "/user-p#/playerlicenseall");
        };
        function playerLicenseAddFailed(result) {
        };

        $scope.LicensePaymentSuccessSliderCloseBtn = LicensePaymentSuccessSliderCloseBtn;
        function LicensePaymentSuccessSliderCloseBtn() {
            global.slideModalShow('#LicensePaymentSuccessSlider', '.page-header', 'S');
            PlayerLicenseCreditCardInfoSliderCloseBtn();
            PlayerLicenseAddSliderCloseBtn();
        };

        //Address
        $scope.onSelectedAddressChange = function () {
            if ($scope.cc.BillingAddressId == -1) {
                global.slideModalShow('#addressSlider', '.page-header', 'M');
            }
        }
        $scope.addressSliderCompExp = function () {
            global.slideModalMinMax('#addressSlider', '.page-header', 'M');
        }
        $scope.addressSliderCloseBtn = function () {
            $scope.cc.BillingAddressId = "";
            global.slideModalShow('#addressSlider', '.page-header', 'M');
        }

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
        function initNewAddress() {
            $scope._newAddress = {
                AddressId: 0,
                StreetNumber: '',
                StreetAddress: '',
                ApartmentSuite: '',
                City: '',
                StateProvince: ($scope.stateList.length > 0) ? $scope.stateList[0].Id : '',
                ZipPostalCode: '',
                Country: ($scope.countryList.length > 0) ? $scope.countryList[0].Id : '',
                AddressTypeId: '',
                AddressType: '',
                FirstName: "",
                LastName: "",
                PhoneNumber: "",
                Email: "",
                OrganizationId: 0
            };
            getAddressTypeList();
        }; 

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
        };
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
                //if ($scope.addressList.length === 1) {
                //    $timeout(function () {
                //        global.slideModalShow('#addressSlider', '.page-header', 'M');
                //    },500);
                //}
                if (init && $scope.addressList.length !== 1) {
                    $scope.cc.BillingAddressId = $scope.addressList[0].Id;
                }
            });
        };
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
                $scope.cc.BillingAddressId = data.Data;
                global.slideModalShow('#addressSlider', '.page-header', 'M');
                initNewAddress();
            });
        }
        //End Address
    }

})(angular.module('PlayerModuleSPA'));