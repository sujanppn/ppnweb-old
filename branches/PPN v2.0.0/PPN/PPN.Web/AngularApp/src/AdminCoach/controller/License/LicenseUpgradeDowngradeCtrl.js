(function (module) {

    module.controller('LicenseUpgradeDowngradeCtrl', LicenseUpgradeDowngradeCtrl);

    LicenseUpgradeDowngradeCtrl.$inject = ['$scope', 'API', '$timeout', 'CommonLookupService', 'alertService', 'dialogService', 'OrgLicenseService'];

    function LicenseUpgradeDowngradeCtrl($scope, API, $timeout, CommonLookupService, alertService, dialogService, OrgLicenseService) {

        $scope.title = 'License Upgrade';
        document.title = $scope.title;

        var _orgId = 0;
        $scope._orgName = "";
        if (localStorage._OrgId && localStorage._OrgId !== '0') {
            _orgId = parseInt(localStorage._OrgId);
            $scope._orgName = global.getMatchedPropertyByProperty(JSON.parse(localStorage._Roles).ROLELIST, "OrganizationId", _orgId, "OrganizationName");
            getCurrentOrgLicense();
        }
        $scope._currentLicenseDetail = {};

        $scope.upgradeDowngradeListViewModel = {
            ListOfProducts: [],
        };

        $scope.updateLicenseChange = updateLicenseChange;
        $scope.upgradeDowngradeViewModel = {};

        function getCurrentOrgLicense() {
            API.getWithParams("/License/OrganizationActiveLicense/" + _orgId).then(function (data) {
                if (data && data.Data) {
                    var data = data.Data;
                    $scope._currentLicenseDetail = data;
                    $scope.upgradeDowngradeViewModel.NumberOfPlayers = $scope._currentLicenseDetail.NumberOfPlayers;

                    if ($scope._currentLicenseDetail.PaymentFrequency == 'Monthly') {
                        $scope.upgradeDowngradeViewModel.TotalPeriodInMonth = 1;
                    } else {
                        $scope.upgradeDowngradeViewModel.TotalPeriodInMonth = 12;
                    }
                    getAdditionalProducts();
                }
            });
        };
        function getAdditionalProducts() {
            API.get('/Organization/GetAdditionalProducts').then(function (data) {
                if (data && data.Data) {
                    $scope.upgradeDowngradeListViewModel.ListOfProducts = data['Data'];
                    for (var i = 0; i < $scope.upgradeDowngradeListViewModel.ListOfProducts.length; i++) {
                        $scope.upgradeDowngradeListViewModel.ListOfProducts[i].Value = false;
                    }
                    setSelectedProducts();
                }
            });
        };


        function setSelectedProducts() {
            angular.forEach($scope.upgradeDowngradeListViewModel.ListOfProducts, function (item, key) {
                angular.forEach($scope._currentLicenseDetail.LicensePackage, function (itm, ky) {
                    if (itm.PPNPackageId == item.PPNPackageId) {
                        item.Value = true;
                    }
                })
            })
        };

        function packageString() {
            var tempList = [];
            angular.forEach($scope.upgradeDowngradeListViewModel.ListOfProducts, function (item, key) {
                if (item.Value) {
                    tempList.push(item.PPNPackageId);
                }
            })
            return tempList.toString();
        };

        function updateLicenseChange() {
            renewLicenseFee();
        };

        $scope._changedPackageViewModel = {};

        function renewLicenseFee() {
            var sendToObj = {};
            sendToObj.NumberOfPlayers = $scope.upgradeDowngradeViewModel.NumberOfPlayers;
            sendToObj.PPNPackageIds = packageString();
            sendToObj.OrgLicenseId = $scope._currentLicenseDetail.OrgLicenseId;
            API.getWithParams('/License/OrgLicensePackageChangeNextBillPrview', sendToObj).then(function (data) {
                if (data && data.Data) {
                    $scope._changedPackageViewModel = data.Data;
                }
            })
        };

        $scope.openUpgaradeDowngradePaymentSlider = function () {
            getAddressList(true);
            $scope.cc.TotalAmount = $scope._changedPackageViewModel.TotalPrice;
            $scope.cc.SaveCreditCard = true;
            getUserCreditCardInfo();
            global.slideModalShow('#upgradeDowngradePaymentSlider', '.page-header', 'S');
        };

        $scope.upgradeDowngradePaymentSliderCloseBtn = function () {
            global.slideModalShow('#upgradeDowngradePaymentSlider', '.page-header', 'S');
        };

        $scope.upgradeDowngradePaymentSliderCompExp = function () {
            global.slideModalMinMax('#upgradeDowngradePaymentSlider', '.page-header', 'S');
        };

        //payment
        
        $scope._showCreditCardInfo = false;
        $scope.upgradeDowngradeViewModel.ChkTermsPolicies = false;
        $scope.cc = {};
        var init = function () {
            $scope.cc = {
                CreditCardNumber: "",
                CardExpirationMonth: "",
                CardExpirationYear: "",
                CardName: "",
                CardCvv2: "",
                TotalAmount: 0,
                OrganizationId: _orgId,
                BillingAddressId: "",
                OrgLicenseBillIds: '',
                SaveCreditCard: true
            };
        }
        $timeout(function () {
            init();
        }, 1000)
        $scope.validYearLookupForCC = CommonLookupService.validYearLookupForCreditCard();
        var _orgLicenseBillId = 0;

        var reloadLicense = function () {
            OrgLicenseService.orgLicenseReload({ Reload: true });
        };

        $scope.creditCardPaymentLicense = function () {

            if (!$scope.upgradeDowngradeViewModel.ChkTermsPolicies) {
                alertService.showDialog("Terms & Conditions", "Please accept terms & policies.")
                .then(function () {
                });
                return;
            }
            dialogService.showDialog('Payment Confirmation', 'Do you want to proceed with the payment?')
         .then(function () {
             //yes
             var saveObj = {
                 OrganizationId: _orgId,
                 //TotalAmount: ($scope.cc.TotalAmount > 0) ? $scope.cc.TotalAmount : 0,
                 CardName: $scope.cc.CardName,
                 BillingAddressId: $scope.cc.BillingAddressId,
                 CreditCardNumber: $scope.cc.CreditCardNumber,
                 CardCvv2: $scope.cc.CardCvv2,
                 CardExpirationMonth: $scope.cc.CardExpirationMonth,
                 CardExpirationYear: $scope.cc.CardExpirationYear,
                 OrgLicenseBillIds: $scope._orgLicenseBillIds,
                 CardId: ($scope._showCreditCardInfo) ? $scope.selectedCC.CardId : '',
                 SaveCreditCard: true,
                 OrgLicenseId: $scope._currentLicenseDetail.OrgLicenseId,
                 NumberOfPlayers: $scope.upgradeDowngradeViewModel.NumberOfPlayers,
                 OrgLicenseBillId: (_orgLicenseBillId > 0) ? _orgLicenseBillId : '',
                 PPNPackageIds: packageString(),
                 TotalPrice: ($scope.cc.TotalAmount > 0) ? $scope.cc.TotalAmount : 0,
             };
             API.post("/License/OrgLicensePackageChangeUpgradePayment", JSON.stringify(saveObj)).then(function (data) {
                 init();
                 global.slideModalShow('#upgradeDowngradePaymentSlider', '.page-header', 'S');
                 if (data.Data) {
                     //$scope._licenseBillPaymentSuccess = data.Data;
                     // global.slideModalShow('#licenseBillPaymentSuccessSlider', '.page-header', 'S');
                 }
                 alert('Thank you for payment.');
                 $timeout(function () {
                     location.assign(baseURL + '/admin-c#/licenseDetail');
                     reloadLicense();
                 }, 500)
             }, function (res) {
                 if (res.MsgCode = 'PAYMENTFAIL') {
                     _orgLicenseBillId = parseInt(res.Data);
                 }
             });
         });
        };

        $scope.ugaradeDowngradeChange = function () {
            if (confirm('Are you sure want to change license?')) {
                var saveObj = {
                    OrganizationId: _orgId,
                    OrgLicenseId: $scope._currentLicenseDetail.OrgLicenseId,
                    NumberOfPlayers: $scope.upgradeDowngradeViewModel.NumberOfPlayers,
                    PPNPackageIds: packageString(),
                    TotalPrice: 0
                };

                API.post("/License/OrgLicensePackageChangeUpgradePayment", JSON.stringify(saveObj)).then(function (data) {
                    $timeout(function () {
                        location.assign(baseURL + '/admin-c#/licenseDetail');
                        reloadLicense();
                    }, 500)
                });
            }
        };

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
            OrganizationId: _orgId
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
            API.get("/Organization/GetOrgBillingAddress/" + _orgId).then(function (data) {
                $scope.addressList = data.Data;
                $scope.addressList.push({ Id: -1, Value: "Add New Address" });
                //if ($scope.addressList.length === 1) {
                //    global.slideModalShow('#addressSlider', '.page-header', 'M');
                //}
                if (init && $scope.addressList.length !== 1) {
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
            API.post("/CoachProfile/SaveUserAddress", JSON.stringify($scope._newAddress)).then(function (data) {
                getAddressList(false);
                $scope.cc.BillingAddressId = data.Data;
                global.slideModalShow('#addressSlider', '.page-header', 'M');
            });
        };

        $scope.onSelectedAddressChange = function () {
            if ($scope.cc.BillingAddressId == -1) {
                global.slideModalShow('#addressSlider', '.page-header', 'M');
            }
        };
        $scope.addressSliderCompExp = function () {
            global.slideModalMinMax('#addressSlider', '.page-header', 'M');
        };

        $scope.addressSliderCloseBtn = function () {
            $scope.cc.BillingAddressId = "";
            global.slideModalShow('#addressSlider', '.page-header', 'M');
        };

        // end Address section
        
        $scope._orgCardList = [];
        $scope.selectedCC = {
            CardId: ""
        };

        var getUserCreditCardInfo = function () {
            API.get("/License/OrgCardNumberGet/" + _orgId + "/false").then(function (data) {
                if (data.Data && data.Data.length) {
                    $scope._orgCardList = data.Data;
                    $scope.selectedCC.CardId = OrgLicenseService.getPrimaryCreditCard(data.Data).Id;
                    $scope._showCreditCardInfo = true;
                }
                else {
                    $scope._showCreditCardInfo = false;
                }
            });
        }

        $scope.showHideCreditCardBtn = function () {
            $scope.cc.SaveCreditCard = true;
            $scope._showCreditCardInfo = !$scope._showCreditCardInfo;
        }
        global.sliderResize();
    };

})(angular.module('AdminCoachModuleSPA'));