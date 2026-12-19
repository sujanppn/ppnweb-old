
(function (module) {

    module.controller('OrgMembershipForPlayerCtrl',
    ['$scope', 'API', '$location', '$timeout', 'dialogService', '$filter', 'CommonLookupService', 'localStorageService',
    function ($scope, API, $location, $timeout, dialogService, $filter, CommonLookupService, localStorageService) {

        $scope.isShowSharedDocSection = false;
        window.document.title = "Memberships";

        var _userId = localStorage["_UserId"];

        $scope._myMembership = {};
        $scope._membershipList = [];

        $scope._userFullName = '';

        var initMembershipModel = function () {
            $scope._myMembership = {};
            $scope._membershipList = [];
        };
        $scope.policies = {
            ChkTermsPolicies: false
        };
        $scope._ProfileImage = '';
        $scope._ProfileImage = localStorage["_ProfileImage"];


        // if parent 
        if (localStorage._UserType) {
            $scope._userType = localStorage._UserType;
        }
        var _selectedChildUserId = 0;
        var _selectedSportsId = 0;
        var _isParent = false;
        if ($scope._userType === "Parent") {
            _isParent = true;
            _selectedChildUserId = localStorageService.getSelectdChildUserId();
            _selectedSportsId = localStorage['_SelectedSportsId'];
        }
        // end if parent

        var GetOrgMembershipDetailByUser = function (orgId) {
            _selectedOrg = orgId;
            var userId = _userId;
            if (_isParent)
                userId = _selectedChildUserId;
            API.getWithParams('/OrgMembership/GetActiveOrgMembershipDetailByUser?orgId=' + orgId + '&userId=' + userId, { ShowLoader: true }).then(function (data) {
                var data = data.Data;
                $scope._myMembership = {};
                if (data) {
                    angular.copy(data, $scope._myMembership);
                    $scope.isMemberShipFound = true;
                } else {
                    $scope._myMembership.OrganizationId = orgId;//$scope._membershipList[0].OrganizationId;
                    $scope.isMemberShipFound = false;
                }

            }, function (res) {
                console.log(res);
            });
        };

        var getMemberShipOrganization = function () {

            var url = '/OrgMembership/OrgMembershipLookup';
            if (_isParent) {
                url = '/OrgMembership/OrgMembershipLookup?UserId=' + _selectedChildUserId;
            }
            API.get(url, { ShowLoader: true }).then(function (data) {
                var data = data.Data;
                if (data && data.OrgMembershipLookupList && data.OrgMembershipLookupList.length) {
                    $scope._membershipList = [];

                    angular.copy(data.OrgMembershipLookupList, $scope._membershipList);
                    $scope._userFullName = $scope._membershipList[0].UserFullName;
                    GetOrgMembershipDetailByUser($scope._membershipList[0].OrganizationId);
                } else {
                    $scope._membershipList = [];
                }
            });
        }; getMemberShipOrganization();

        $scope.getMyMembershipPlan = function (orgId) {
            $scope._myMembership = {};
            if (orgId > 0) {
                try {
                    $scope._myMembership = global.getMatchedPropertyByProperty($scope._membershipList, 'OrganizationId', orgId, null);
                    _selectedOrg = $scope._myMembership.OrganizationId;
                    GetOrgMembershipDetailByUser($scope._myMembership.OrganizationId);
                } catch (e) {
                    console.log(e);
                }
            }
            else {
                $scope._myMembership = {};
                angular.copy($scope._membershipList[0], $scope._myMembership);
                _selectedOrg = $scope._myMembership.OrganizationId;
                GetOrgMembershipDetailByUser($scope._myMembership.OrganizationId);
            }
            // global.slideModalShow('#membershipDetailSlider', '.page-header', 'S');

        };

        $scope.membershipDetailSliderCloseBtn = function () {
            global.slideModalShow('#membershipDetailSlider', '.page-header', 'S');
        };

        //Credit card
        $scope.cc = {};
        var initCreditCard = function () {
            $scope.cc = {
                CreditCardNumber: "",
                CardExpirationMonth: "",
                CardExpirationYear: "",
                CardName: "",
                CardCvv2: "",
                TotalAmount: $scope._myMembership.TotalAmt,
                OrganizationId: 0,
                BillingAddressId: "",
                RecurringPaymentEnable: false,
                RecurringPayment: 2
            };
        };
        var _selectedOrg = 0;
        $scope.isCreditCardNumberValid = false;

        $scope.goToInvoiceAndPayment = function () {
            location.assign(baseURL + '/user-p#/playerMembershipPayments');
        };

        //$scope._openCreditCardSlider = function (_currMembership) {
        //$scope._myMembership.TotalAmt = _currMembership.TotalAmt > 0 ? _currMembership.TotalAmt : 0.00;
        //$scope._myMembership.OrgMembershipBillId = _currMembership.OrgMembershipBillId;
        //initCreditCard();
        //getAddressList(true);
        //global.slideModalShow('#creditCardPaymentSlider', '.page-header', 'S');
        //};

        $scope.creditCardPayment = function () {

            if (!$scope.policies.ChkTermsPolicies) {
                alert("Please accept terms & policies to proceed.");
                return;
            }
            dialogService.showDialog("Payment Confirmation", "Do you want to proceed with the payment?").then(function (res) {
                //if yes
                var saveObj = {
                    OrgMembershipBillId: $scope._myMembership.OrgMembershipBillId,
                    OrganizationId: $scope._myMembership.OrganizationId,
                    TotalAmount: $scope._feeWithCrTrAndTotalAmt,
                    Remarks: "",
                    PaymentMethodSystemName: "",
                    CardType: "",
                    CardName: $scope.cc.CardName,
                    BillingAddressId: $scope.cc.BillingAddressId,
                    CreditCardNumber: $scope.cc.CreditCardNumber, //($scope.isCreditCardNumberValid) ? $scope.cc.CreditCardNumber : "",
                    CardCvv2: $scope.cc.CardCvv2,
                    CardExpirationMonth: $scope.cc.CardExpirationMonth,
                    CardExpirationYear: $scope.cc.CardExpirationYear,
                    RecurringPaymentEnable: false,
                    UserId: 0
                };
                if (_isParent)
                    saveObj.UserId = _selectedChildUserId;

                API.post("/OrgMembership/OrgMembershipCreditCardPaymentPlayer", JSON.stringify(saveObj)).then(function (data) {

                    alert("Thank you for your payment.");
                    $scope.getMyMembershipPlan(_selectedOrg);
                    getOrgMembershipBillPlayer();
                    $scope.creditCardPaymentSliderCloseBtn();
                    initCreditCard();
                    $timeout(function () { location.reload(); }, 1000);
                });
            });
        };

        $scope.onSelectedAddressChange = function () {
            if ($scope.cc.BillingAddressId == -1) {
                getCountryList();
                getAddressTypeList();
                global.slideModalShow('#addressSlider', '.page-header', 'M');
            }
        };

        $scope.creditCardPaymentSliderCompExp = function () {
            global.slideModalMinMax('#creditCardPaymentSlider', '.page-header', 'S');
        };

        $scope.creditCardPaymentSliderCloseBtn = function () {
            global.slideModalShow('#creditCardPaymentSlider', '.page-header', 'S');
        };
        global.sliderResize();

        $scope.addressSliderCompExp = function () {
            global.slideModalMinMax('#addressSlider', '.page-header', 'M');
        };

        $scope.addressSliderCloseBtn = function () {
            $scope.cc.BillingAddressId = "";
            global.slideModalShow('#addressSlider', '.page-header', 'M');
        };

        $scope.$on('openCreditCardSlider', function (evt, args) {
            global.slideModalShow('#creditCardPaymentSlider', '.page-header', 'S');
            getAddressList(true);
        });

        $scope.validYearLookupForCC = CommonLookupService.validYearLookupForCreditCard();

        //Address section
        var initAddressForm = function () {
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
        };

        $scope.TotalPadingAmount = 0;
        $scope.isPaySingle = false;
        $scope.pendingPaymetList = [];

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
        };

        var getAddressList = function (init) {
            $scope.addressList = [];
            API.get("/Profile/GetBillingAddress").then(function (data) {
                $scope.addressList = data.Data;
                $scope.addressList.push({ Id: -1, Value: "Add New Address" });

                if ($scope.addressList.length === 1) {
                    initAddressForm();
                    getCountryList();
                    getAddressTypeList();

                    //$scope.cc.BillingAddressId = $scope.addressList[0].Id;
                    global.slideModalShow('#addressSlider', '.page-header', 'M');
                }
                if (init) {
                    $scope.cc.BillingAddressId = $scope.addressList[0].Id;
                }

            });
        };

        $scope.onChangeRecurringPayment = function () {
            //if(cc.RecurringPayment==1)
            //{
            //    $scope.cc.RecurringPaymentEnable = true;
            //} else {
            //    $scope.cc.RecurringPaymentEnable = false;
            //}
        };

        var getAddressTypeList = function () {
            API.get("/Values/GetAddressType").then(function (data) {
                $scope.addressTypeList = data;
                var tempAddressId = global.getMatchedPropertyByProperty($scope.addressTypeList, 'Value', 'Billing', 'Id');
                $scope._newAddress.AddressTypeId = (tempAddressId) ? tempAddressId : '';
            });
        };

        $scope._saveAddress = function () {
            if ($scope._newAddress.PhoneNumber) {
                $scope._newAddress.PhoneNumber = global.removeSpecialCharsFromNumber($scope._newAddress.PhoneNumber);
            }
            API.post("/Profile/SaveUserAddress", JSON.stringify($scope._newAddress)).then(function (data) {
                getAddressList(false);
                $scope.cc.BillingAddressId = data.Data;
                global.slideModalShow('#addressSlider', '.page-header', 'M');
            }, function (errRes) {
                getAddressList(false);
            });
        };

        var getOrgMembershipBillPlayer = function () {

            var requestModel = {};
            requestModel.BillState = 'pending';
            requestModel.ShowAll = 1;
            $scope.TotalPadingAmount = 0;
            if (_isParent)
                requestModel.UserId = _selectedChildUserId;
            API.getWithParams("/OrgMembership/OrgMembershipBillPlayer", requestModel, { ShowLoader: true }).then(function (data) {
                $scope.pendingPaymetList = [];
                angular.copy(data.Data.OrgMembershipBill, $scope.pendingPaymetList)
                if ($scope.pendingPaymetList.length > 1) {

                    for (var i = 0; i < $scope.pendingPaymetList.length; i++) {
                        $scope.TotalPadingAmount += $scope.pendingPaymetList[i].BillTotalAmt;
                    }

                } else {
                    if ($scope.pendingPaymetList.length) {
                        $scope.TotalPadingAmount += $scope.pendingPaymetList[0].BillTotalAmt;
                        $scope.isPaySingle = true;
                    }
                }
                getMemberShipOrganization();
                $timeout(function () {
                    if ($scope._membershipList.length > 0) {
                        $('#NoactivememshipId').hide();
                    } else {
                        $('#NoactivememshipId').show();
                    }
                }, 500)

            });
        };
        getOrgMembershipBillPlayer();

        $scope.cancleMembership = function (item) {

            $scope._currentCancelMemberData = {};
            $scope._currentCancelMemberData = item;
            $scope._currentCancelMemberData.CancelFromDate = moment(new Date().toString()).format('MM/DD/YYYY');
            if (confirm('Are you sure want to cancel membership ?')) {
                global.slideModalShow('#PlayerCancelMembershipSlider', '.page-header', 'S');
            }
        };

        $scope._saveDataCancelMembership = function () {
            var objSaveModel = {};
            objSaveModel.OrgMembershipRegistrationId = $scope._currentCancelMemberData.OrgMembershipRegistrationId;
            objSaveModel.DiscontinueFrom = $scope._currentCancelMemberData.CancelFromDate;
            //if (moment(new Date().toString()).format('MM/DD/YYYY') == moment($scope._currentCancelMemberData.CancelFromDate.toString()).format('MM/DD/YYYY')) {
            //    objSaveModel.DiscontinueFrom = '';
            //}
            API.post('/OrgMembership/OrgMemberShipCancel', objSaveModel).then(function (data) {

                GetOrgMembershipDetailByUser(_selectedOrg);
                $scope.PlayerCancelMembershipSliderCloseBtn();
                getOrgMembershipBillPlayer();
                getMemberShipOrganization();
            });
        };

        $scope.PlayerCancelMembershipSliderCloseBtn = function () {
            global.slideModalShow('#PlayerCancelMembershipSlider', '.page-header', 'S');
            $('#PlayerCancelMembershipSlider.popupSlide').attr('size', '');
        };

        $scope.PlayerCancelMembershipSliderCompExp = function () {
            global.slideModalMinMax('#PlayerCancelMembershipSlider', '.page-header', 'S');
        };

        $scope._selectBillSlider = function () {
            global.slideModalShow('#selectBillAndPaySlider', '.page-header', 'M');
        };

        $scope.selectBillAndPaySliderCompExp = function () {
            global.slideModalMinMax('#selectBillAndPaySlider', '.page-header', 'M');
        };

        $scope.selectBillAndPaySliderCloseBtn = function () {
            global.slideModalShow('#selectBillAndPaySlider', '.page-header', 'M');
        };

        //Get player org memberships
        $scope._playerMembershipList = [];
        var getPlayerOrgMembershipList = function () {

            var userId = _userId;
            if (_isParent)
                userId = _selectedChildUserId;
            API.get('/OrgMembership/GetPlayerOrgMembershipList/' + userId, { ShowLoader: true }).then(function (data) {
                data = data.Data;
                $scope._playerMembershipList = [];
                if (data) {
                    $scope._playerMembershipList = data;
                    $scope.isMemberShipFound = true;
                } else {
                    $scope.isMemberShipFound = false;
                }

            }, function (res) {
                console.log(res);
            });
        };
        getPlayerOrgMembershipList();

        $scope.cancleOrgMembership = function (orgMembershipRegistrationId) {
            dialogService.showDialog("Membership Cancel Confirmation", "Do you want to cancel this membership?").then(function (res) {
                //if yes
                var model = {
                    OrgMembershipRegistrationId: orgMembershipRegistrationId,
                    DiscontinueFrom: moment.utc().format("MM/DD/YYYY")
                };
                API.post('/OrgMembership/OrgMemberShipCancel', model).then(function (data) {
                    getPlayerOrgMembershipList();
                    $scope.getMyMembershipPlan($scope._myMembership.OrganizationId);
                });
            });
        }

        var dummyOrgLogoURL = baseURL + '/WebContent/assets/images/logo-sm.png';
        var dummyOrgBrandImageURL = baseURL + '/WebContent/assets/images/slider/Slider3G.jpg';
        $scope._orgProfile = {};
        $scope.orgSharedFiles = [];
        $scope.getOrgPublicProfile = function (orgId) {

            $timeout(function () {
                getOrgSharedFiles(orgId);
            }, 0);
            $scope.getMyMembershipPlan(orgId);

            API.get('/OrgPublic/GetOrgPublicProfile/' + orgId, { ShowLoader: true }).then(function (data) {
                $scope._orgProfile = data.Data;
                if ($scope._orgProfile.ProfilePhoto) {
                    $scope.orgLogo = $scope._orgProfile.ProfilePhoto;
                } else {
                    $scope.orgLogo = dummyOrgLogoURL;
                }
                if ($scope._orgProfile.BrandImage) {
                    $scope._showBrandImg = true;
                    $scope.orgBrandImage = $scope._orgProfile.BrandImage;
                }
                else if ($scope._orgProfile.PrimaryColor) {
                    $scope._showBrandImg = false;
                }
                else {
                    $scope._showBrandImg = true;
                    $scope.orgBrandImage = dummyOrgBrandImageURL;
                }
                //org public profile slider
                global.slideModalShow('#orgPublicProfileSlider', '.page-header', 'F');

                var spbOpenFlag = false;
                $(document).on('click', 'button.btn.show-more', function () {
                    if (spbOpenFlag) {
                        $('.short-profile__body').css({ 'height': '70px' });
                        $('.short-profile__body').addClass('close-body');
                        $(this).find('i.fa').addClass('fa-chevron-circle-down').removeClass('fa-chevron-circle-up');
                        spbOpenFlag = !spbOpenFlag;
                    } else {
                        $('.short-profile__body').css({ 'height': 'auto' });
                        $('.short-profile__body').removeClass('close-body');
                        $(this).find('i.fa').removeClass('fa-chevron-circle-down').addClass('fa-chevron-circle-up');
                        spbOpenFlag = !spbOpenFlag;
                    }
                });
                $(document).on('click', '#orgPublicProfileSliderCloseBtn', function () {
                    $('.short-profile__body').css({ 'height': '70px' });
                    $('.short-profile__body').addClass('close-body');
                    $('button.btn.show-more').find('i.fa').addClass('fa-chevron-circle-down').removeClass('fa-chevron-circle-up');
                    spbOpenFlag = false;
                });
                $timeout(function () {
                    if ($scope._orgProfile.OrgIntroduction.length > 0 && $('.short-profile__body >pre').height() > 70) {
                        $('.short-profile__body').addClass('close-body');
                        $('.short-profile__more').css({ 'display': 'block' });
                    } else {
                        $('.short-profile__more').css({ 'display': 'none' });
                        $('.short-profile__body').removeClass('close-body');
                    }
                }, 1000);

            });
        };
        $scope.orgPublicProfileSliderCompExp = function () {
            global.slideModalMinMax('#orgPublicProfileSlider', '.page-header', 'F');
        };

        $scope.orgPublicProfileSliderCloseBtn = function () {
            global.slideModalShow('#orgPublicProfileSlider', '.page-header', 'F');
        };
        var getOrgSharedFiles = function (orgId) {
            var url = '/organization/GetOrgSharedFiles/' + orgId;
            if (_isParent)
                url = '/organization/GetOrgSharedFiles/' + orgId + '/' + _selectedChildUserId;
            API.getWithParams(url).then(function (data) {
                data = data.Data;
                $scope.orgSharedFiles = data;
            });
        };
    }]);

})(angular.module('PlayerModuleSPA'));