
(function (module) {


    module.controller('AddressCtrl', ['$scope', 'API', function ($scope, API) {

        var userTimezone = new Date().getTimezoneOffset() * (-1);

        $scope.CoachAdd = {
            AddressId: '0',
            StreetNumber: '',
            StreetAddress: '',
            ApartmentSuite: '',
            City: '',
            StateProvince: '',
            ZipPostalCode: '',
            Country: '',
            AddressTypeId: '',
            AddressType: '',
            FirstName: '',
            LastName: '',
            Email: '',
            PhoneNumber: ''
        };

        //Notificatioin by signalR
        API.get("/CoachProfile/GetUserAddressCount").then(function (data) {
            $scope.Notification = data;
        });


        $scope.GetCountryList = {};
        var GetCountryList = function () {
           
            API.get("/Values/GetCountry").then(function (data) {
                $scope.GetCountryList = data;
                $scope.CoachAdd.Country = ($scope.GetCountryList.length > 0) ? $scope.GetCountryList[0].Id : '';
                $scope.CountrySelectedIndexChange();
            });
        }

        $scope.CountrySelectedIndexChange = function () {
          
            API.get("/Values/GetState/" + $scope.CoachAdd.Country).then(function (data) {
                $scope.StateListByCountryID = (data);
                $scope.CoachAdd.StateProvince = ($scope.StateListByCountryID.length > 0) ? $scope.StateListByCountryID[0].Id : '';
            });
        }


        GetCountryList();


        var getUserAddress = function () {

            API.get("/CoachProfile/GetUserAddress_v2").then(function (data) {
                if (data && data['Data'])
                {
                    $scope.GetUserAddressList = data['Data'];
                }          

            });
        }

        var GetAddressTypeList = function () {

            API.get("/Values/GetAddressType").then(function (data) {
                $scope.UserTypeList = data;
                $scope.CoachAdd.AddressTypeId = ($scope.UserTypeList.length > 0) ? $scope.UserTypeList[0].Id : '';
            });
        }
        GetAddressTypeList();


        var _CleanForm = function () {

            $scope.modelErrors = [];
            $scope.CoachAdd.TitleName = "Add New Address ";
            $scope.CoachAdd.AddressId = '0';
            $scope.CoachAdd = {};
            $scope.CoachAdd.Country = ($scope.GetCountryList.length > 0) ? $scope.GetCountryList[0].Id : '';
            $scope.CoachAdd.StateProvince = ($scope.StateListByCountryID.length > 0) ? $scope.StateListByCountryID[0].Id : '';
            $scope.CoachAdd.AddressTypeId = ($scope.UserTypeList.length > 0) ? $scope.UserTypeList[0].Id : '';
        };

        $scope.AddForm = function () {
            _CleanForm();
            $scope.TitleName = "Add Address ";
            // $("#add-address").modal('show');
            global.slideModalShow('#AdressSlider', '.page-header', 'S');
        }

        getUserAddress();


        $scope.AdressSliderCloseBtn = function () {
            global.slideModalShow('#AdressSlider', '.page-header', 'S');
            $('#AdressSlider.popupSlide').attr('size', '');
        }

        $scope.AdressSliderCompExp = function () {
            global.slideModalMinMax('#AdressSlider', '.page-header', 'S');

        }



        $scope.close = function () {

            _CleanForm();
            //getUserAddress();


        };

        $scope.SummitCoachAddress = function () {

            // $scope._m.RecaptchaResponse = ($("#g-recaptcha-response") != undefined) ? $("#g-recaptcha-response").val() : '';
            var isModelValid = true;
            if ($scope.CoachAdd.PhoneNumber) {
                $scope.CoachAdd.PhoneNumber = global.removeSpecialCharsFromNumber($scope.CoachAdd.PhoneNumber);
            }
            if (isModelValid) {

                API.post('/CoachProfile/SaveUserAddress', JSON.stringify($scope.CoachAdd)).then(function (data) {
                    //console.log(data);
                    _CleanForm();
                    getUserAddress();
                    global.slideModalShow('#AdressSlider', '.page-header', 'S');
                    $('#AdressSlider.popupSlide').attr('size', '');
                });
            }
        };

        $scope.updateUserAddress = function (ObjAddress) {

            $scope.TitleName = "Edit  Address ";
            angular.copy(ObjAddress, $scope.CoachAdd);
            // $("#add-address").modal('show');
            global.slideModalShow('#AdressSlider', '.page-header', 'S');


        };

        $scope.deleteUserAddress = function (addressId) {

            if (confirm('Do you want to delete?')) {
                API.delete("/CoachProfile/DelUserAddress/" + addressId).then(function (data) {
                    getUserAddress();

                });
            }
        }
    }]);

    module.controller('CreditCardCaptureCtrl', ['$scope', 'API', 'dialogService', 'alertService', 'localStorageService', 'CommonLookupService',
    function ($scope, API, dialogService, alertService, localStorageService, CommonLookupService) {

        var _orgId = localStorageService.getOrgId();
        var _myUserId = localStorageService.userId;

        $scope._ccInfo = null;
        $scope._ccInfoNew = {};
        var initCardDetail = function () {
            $scope._ccInfoNew = {
                "Id": 0,
                "CardType": "",
                "CardName": "",
                "CardNumber": "",
                "MaskedCreditCardNumber": "",
                "CardCvv2": "",
                "CardExpirationMonth": "",
                "CardExpirationYear": "",
                "UserId": _myUserId,
                "OrganizationId": null, //_orgId,
                "BillingAddressId": ''
            };
        }
        
        //initCardDetail();
        var mapMonths = [
            { Id: 1, Value: "January" },
            { Id: 2, Value: "February" },
            { Id: 3, Value: "March" },
            { Id: 4, Value: "April" },
            { Id: 5, Value: "May" },
            { Id: 6, Value: "June" },
            { Id: 7, Value: "July" },
            { Id: 8, Value: "August" },
            { Id: 9, Value: "September" },
            { Id: 10, Value: "October" },
            { Id: 11, Value: "November" },
            { Id: 12, Value: "December" },
        ];

        var getUserCreditCardInfo = function () {
            API.get("/License/CardNumberGet").then(function (data) {
                if (data.Data) {
                    if (data.Data.CardExpirationMonth) {
                        data.Data.CardExpirationMonthName = data.Data.CardExpirationMonth; //global.getMatchedPropertyByProperty(mapMonths, "Id", data.Data.CardExpirationMonth, "Value");
                    }
                    if (data.Data.CardExpirationYear) {
                        data.Data.CardExpirationFullYear = data.Data.CardExpirationYear; //(new Date()).getFullYear().toString().substring(0, 2) + data.Data.CardExpirationYear;
                    }
                    $scope._ccInfo = data.Data;
                }
            });
        }
        getUserCreditCardInfo();


        $scope._addNewCreditCard = function (id) {
            getAddressList(true);
            if (id) {
                $scope._ccInfoNew = {};
                $scope._ccInfoNew.Id = $scope._ccInfo.Id;
                $scope._ccInfoNew.CardType = $scope._ccInfo.CardType;
                $scope._ccInfoNew.CardName = $scope._ccInfo.CardName;
                $scope._ccInfoNew.CardNumber = "";
                $scope._ccInfoNew.MaskedCreditCardNumber = "";
                $scope._ccInfoNew.CardCvv2 = "";
                $scope._ccInfoNew.CardExpirationMonth = ""; //$scope._ccInfo.CardExpirationMonth;
                $scope._ccInfoNew.CardExpirationYear = ""; //parseInt($scope._ccInfo.CardExpirationYear);
                $scope._ccInfoNew.UserId = _myUserId;
                $scope._ccInfoNew.OrganizationId = null; //_orgId;
                $scope._ccInfoNew.BillingAddressId = $scope._ccInfo.BillingAddressId;
            }
            else {
                initCardDetail();
            }
            global.slideModalShow('#creditCardCaptureSlider', '.page-header', 'S');
        }

        $scope._creditCardCapture = function () {
            
            if (!$("#tikCcinfoTermsAndPolicy").prop("checked")) {
                alertService.showDialog("Warning", "Please accept terms & policies to proceed.");
                return;
            }

            var saveObj = {
                Id: $scope._ccInfoNew.Id,
                CreditCardNumber: $scope._ccInfoNew.CardNumber,
                MaskedCreditCardNumber: "",
                CardCvv2: $scope._ccInfoNew.CardCvv2,
                CardType: $scope._ccInfoNew.CardType,
                CardName: $scope._ccInfoNew.CardName,
                CardExpirationMonth: $scope._ccInfoNew.CardExpirationMonth,
                CardExpirationYear: $scope._ccInfoNew.CardExpirationYear,
                UserId: _myUserId,
                OrganizationId: null, //_orgId,
                BillingAddressId: $scope._ccInfoNew.BillingAddressId,
            };
            API.post("/License/CardNumberUpdate", JSON.stringify(saveObj)).then(function (data) {
                getUserCreditCardInfo();
                global.slideModalShow('#creditCardCaptureSlider', '.page-header', 'S');
            });
        }
        
        $scope._deleteCreditCardInfo = function () {
            if ($scope._ccInfo.Id) {
                dialogService.showDialog("Delete Confirmation", "Do you want to delete this information?")
                .then(function (data) {

                    API.delete("/License/CardNumberDelete/" + $scope._ccInfo.Id).then(function (data) {
                        $scope._ccInfo = null;
                    });
                })
            }
            else {
                alertService.showDialog("Error", "Credit Card not found.")
            }
        }
        
        $scope.creditCardCaptureSliderCloseBtn = function () {
            global.slideModalShow('#creditCardCaptureSlider', '.page-header', 'S');
            $('#creditCardInfoSlider.popupSlide').attr('size', '');
        }

        $scope.creditCardCaptureSliderCompExp = function () {
            global.slideModalMinMax('#creditCardCaptureSlider', '.page-header', 'S');
        }

        $scope.validYearLookupForCC = CommonLookupService.validYearLookupForCreditCard();
        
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
                    getCountryList();
                    getAddressTypeList();
                    global.slideModalShow('#addressSlider', '.page-header', 'M');
                }
                if (init && $scope.addressList.length > 1) {
                    $scope._ccInfoNew.BillingAddressId = $scope.addressList[0].Id;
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

        $scope._saveAddress = function () {
            if ($scope._newAddress.PhoneNumber) {
                $scope._newAddress.PhoneNumber = global.removeSpecialCharsFromNumber($scope._newAddress.PhoneNumber);
            }
            API.post("/Profile/SaveUserAddress", JSON.stringify($scope._newAddress)).then(function (data) {
                getAddressList(false);
                $scope._ccInfoNew.BillingAddressId = data.Data;
                global.slideModalShow('#addressSlider', '.page-header', 'M');
            });
        }

        $scope.onSelectedAddressChange = function () {
            if ($scope._ccInfoNew.BillingAddressId == -1) {
                getCountryList();
                getAddressTypeList();
                global.slideModalShow('#addressSlider', '.page-header', 'M');
            }
        }

        $scope.addressSliderCompExp = function () {
            global.slideModalMinMax('#addressSlider', '.page-header', 'M');
        }

        $scope.addressSliderCloseBtn = function () {
            $scope._ccInfoNew.BillingAddressId = "";
            global.slideModalShow('#addressSlider', '.page-header', 'M');
        }

    }]);

})(angular.module('AdminCoachModuleSPA'));