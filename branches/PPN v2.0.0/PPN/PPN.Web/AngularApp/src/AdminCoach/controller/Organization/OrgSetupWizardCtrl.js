
(function (module) {

    module.controller('OrgSetupWizardCtrl', ['$scope', 'API', '$location', '$timeout', 'CommonLookupService', 'inform', 'OrgRoleService', 'OrgLicenseService',
        function ($scope, API, $location, $timeout, CommonLookupService, inform, OrgRoleService, OrgLicenseService) {

            window.document.title = "Organization Wizard";

            /**** ORGANIZATION SETUP ****/

            $scope._licenseType = "premium";
            $scope._selectedLicensePremium = {};
            $scope._selectedLicenseTeamlicense = {};
            $scope._listOfAdditionalProductsForTeamLicense = [];
            $scope._teamLicenseMonthlyBasePrice = 0;

            $scope.switchLicenseType = function (licenseType) {
                if (licenseType == 'prem') {
                    $scope._orgSetup.NumberOfPlayers = 0;
                    $scope._netCost = 0;
                    $scope._orgSetup.TotalPeriodInMonth = 1;

                    for (var i = 0; i < $scope._listOfAdditionalProducts.length; i++) {
                        $scope._listOfAdditionalProducts[i].Value = false;
                    }
                }

                if (licenseType == 'team') {
                    $scope._orgSetup.NumberOfTeamLicense = 1;
                    $scope._netCost = $scope._teamLicenseMonthlyBasePrice;
                    $scope._orgSetup.TotalPeriodInMonth = 1;
                }

            }

            var _orgId = 0;
            if (localStorage['_OrgId'] && localStorage['_OrgId'] !== '0') {
                _orgId = localStorage['_OrgId'];
            }

            var orgWizard = null;

            orgWizard = new global.customFormWizard();

            $scope._parentablesList = [];
            var getParentablesList = function (item) {
                $scope._parentablesList = [];
                API.get("/organization/ParentLookup/" + _orgId + '/' + item.OrganizationId).then(function (data) {
                    if (data && data.Data.length > 0) {
                        $scope._parentablesList = data.Data;

                        var data = global.getMatchedPropertyByProperty($scope._parentablesList, 'Id', parseInt(_orgId), null);
                        if (data) {
                            $scope._orgSetup.ParentId = parseInt(_orgId);
                        }
                    }
                });
            };


            $scope.getSelectedParentId = function (selectedParentId) {
                if (!(selectedParentId > 0)) {
                    $('#msgDisplayNoneSelectId').show();
                } else {
                    $('#msgDisplayNoneSelectId').hide();
                }
            };


            $scope._isShowParentable = false;
            var path = $location.search();
            if (path) {
                if (path.child && path.child == 'true') {
                    $scope._isShowParentable = true;
                    var item = {};
                    item.OrganizationId = 0;
                    if (_orgId > 0) {
                        getParentablesList(item);
                    }

                } else {
                    $scope._isShowParentable = false;
                }
            }

            $scope.isCountryDisabled = false;
            $scope.isShowTrialBtn = true,
                $scope._userName = localStorage._FirstName + ' ' + localStorage._LastName;


            $scope._isOrgSetupOnlyNoPaymentDone = false;
            $scope._d = {
                OrgTypes: [],
                Countries: [],
                States: [],
                Sports: [],
                TimezoneList: []
            };

            var initOrg = function () {
                $scope._orgSetup = {
                    OrganizationId: 0,
                    OrganizationName: '',
                    OrganizationTypeId: '',
                    ProfilePhoto: '',
                    OrgEmailAddress: '',
                    TaxID: '',
                    OrgSportsId: '',
                    StreetNumber: '',
                    OrgAddress1: '',
                    OrgAddress2: '',
                    OrgZipCode: '',
                    OrgStateId: '',
                    OrgCountryId: '',
                    PhoneNumber: '',
                    Website: '',
                    GoverningOrganization: '',
                    League: '',
                    PrimaryColor: '#00ccff',
                    SecondaryColor: '#000000',
                    TimeZone: '',
                    SportsName: '',
                    StateName: '',
                    CountryName: '',
                    OrganizationTypeName: '',
                    TimeZoneName: '',
                    OrgIntroduction: '',
                    BrandImage: '',
                    OrgFooter: '',
                    PPNDomain: "ppnsports_" + (new Date).getTime().toString(),
                    OrgCity: '',

                    //License
                    LicenseTypeId: '',
                    NumberOfPlayers: '',
                    IsPaymentusingPPN: '',
                    IsDirectDeposit: '',
                    PaymentFrequency: '',
                    PPNPackageIds: '',
                    IsTrial: '',
                    LicenseAmount: '',
                    // parameter for Mailing address
                    MailingAddressType: '',
                    MailingAddress1: '',
                    MailingAddress2: '',
                    MailingCity: '',
                    MailingCountryId: '',
                    MailingStateId: '',
                    MailingZipCode: '',
                    MailingApartmentSuite: '',
                    //Parameter for Bank
                    AccountName: '',
                    AccountNumber: '',
                    RoutingNumber: '',
                    BankName: '',
                    BillingAddress: '',
                    FirstName: '',
                    LastName: '',
                    BillingSuitApartmentNumber: '',
                    BillingCountryId: '',
                    BillingStateId: '',
                    BillingCity: '',
                    BillingZipCode: '',
                    BillingPhoneNumber: '',
                    BillingFirstName: '',
                    BillingLastName: '',
                    CreditCardNumber: '',
                    CardExpirationYear: '',
                    CardExpirationMonth: '',
                    CardCvv2: '',
                    CardName: '',
                    SaveCreditCard: true,
                    BillingAddressId: '',
                    IsSameAsMailingAddress: false,
                    chkTermsPolicies: false,

                    //For Team License
                    NumberOfTeamLicense: 1

                };
            }
            initOrg();
            $scope._isForm1 = false;
            var getOrganizationLookup = function (isInit) {
                API.get('/CommonLookup/GetGeneralLookupJSON/ORGANIZATIONTYPE').then(function (data) {
                    if (data !== null && data !== undefined) {
                        $scope._d.OrgTypes = data.ORGANIZATIONTYPE;
                        if (isInit && $scope._d.OrgTypes.length > 0) {
                            $scope._orgSetup.OrganizationTypeId = $scope._d.OrgTypes[0].Id;
                        }
                    }
                });
            };

            var getTimezoneLookup = function () {
                API.get('/CommonLookup/GetGeneralLookupJSON/PPNTIMEZONE').then(function (data) {
                    if (data) {
                        $scope._d.TimezoneList = data.PPNTIMEZONE;
                        $scope._orgSetup.TimeZone = $scope._d.TimezoneList[0].Identifier;
                    }
                });
            };
            getTimezoneLookup();

            var getSportsType = function (isInit) {
                API.get('/SportsType').then(function (data) {
                    $scope._d.Sports = data;
                    if (isInit) {
                        $scope._orgSetup.OrgSportsId = ($scope._d.Sports.length) ? $scope._d.Sports[0].Id : '';
                    }
                    var sportsId = localStorage._OrgSportsId;
                    if ($scope._isShowParentable) {
                        $scope._orgSetup.OrgSportsId = parseInt(sportsId);
                    }
                });
            };

            var getCountries = function (isInit) {

                API.get("/Values/GetCountry").then(function (data) {
                    $scope._d.Countries = data;
                    if (isInit) {
                        $scope._orgSetup.OrgCountryId = $scope._d.Countries[0].Id;
                        $scope._orgSetup.MailingCountryId = $scope._d.Countries[0].Id;
                        $scope._orgSetup.BillingCountryId = $scope._d.Countries[0].Id;
                        $scope.OnCountryChange(true);
                    }
                    //$scope.isCountryDisabled = true;
                });
            };

            //quick fix for default sports from profile
            var getCoachPublicProfile = function () {
                API.get('/CoachProfile/GetBasicInitialInfo').then(function (data) {
                    $scope._orgSetup.OrgSportsId = data.SportsId;
                    var sportsId = localStorage._OrgSportsId;
                    if ($scope._isShowParentable) {
                        $scope._orgSetup.OrgSportsId = sportsId;
                    }
                    $scope._orgSetup.OrgEmailAddress = data.Email;
                    try {
                        setTimeout(function () {
                            $scope._orgSetup.SportsName = global.getMatchedPropertyByProperty($scope._d.Sports, 'Id', $scope._orgSetup.SportsId, 'Value');
                        }, 1000);
                    } catch (e) {
                    }
                });
            };

            $scope.OnCountryChange = function (isInit) {
                if ($scope._orgSetup.OrgCountryId === undefined) {
                    return;
                }
                API.get("/Values/GetState/" + $scope._orgSetup.OrgCountryId).then(function (data) {
                    $scope._d.States = data;
                    if (isInit) {
                        $scope._orgSetup.OrgStateId = ($scope._d.States.length > 0) ? $scope._d.States[0].Id : '';
                        $scope._orgSetup.BillingStateId = ($scope._d.States.length > 0) ? $scope._d.States[0].Id : '';
                        $scope._orgSetup.MailingStateId = ($scope._d.States.length > 0) ? $scope._d.States[0].Id : '';
                    }
                });
            };

            //Initially load org informations        
            getCountries(true);
            getSportsType(false);
            getOrganizationLookup(true);

            if (!$scope._isShowParentable) {
                getCoachPublicProfile();
            }

            /**** LICENSE SETUP ****/
            var _userType = "";
            var dateToday = moment().format("MM/DD/YYYY");
            if (localStorage._UserType) {
                _userType = localStorage._UserType;
            }
            $scope._orgSetup = {};
            $scope.isEnterprise = false;
            $scope.showUseAsTrial = true;
            $scope.trialDays = 0;
            $scope._selectedLicense = {};
            $scope._licenseTypeLookup = [];
            $scope._licenseSubTypeLookup = [];
            $scope._netCost = 0;
            $scope._totalNetCost = 0;
            $scope._playerCost = 0;
            $scope._playerLicenseCost = 0;
            $scope._additionalCost = 0;
            var _listOfAdditionalProducts = [];

            $scope._isPreOrg = false;

            if (_orgId > 0) {
                $scope._isPreOrg = true;
            } else {
                $scope._isPreOrg = false;
            }

            $scope._orgSetup.IsPaymentusingPPN = true;
            $scope.validYearLookupForCC = CommonLookupService.validYearLookupForCreditCard();
            $scope._orgSetup.NumberOfPlayers = 0;
            var getLicenseDescription = function () {
                API.get("/License/GetLicenseType/" + _userType).then(function (data) {
                    $scope._selectedLicense = {};
                    if (data && data.Data) {
                        $scope._selectedLicense = data.Data;

                        angular.forEach($scope._selectedLicense, function (item) {
                            if (item.LookupName == "premium") {
                                $scope._selectedLicensePremium = item;
                            };
                            if (item.LookupName == "teamlicense") {
                                $scope._selectedLicenseTeamlicense = item;
                                $scope._teamLicenseMonthlyBasePrice = $scope._selectedLicenseTeamlicense.MonthlyBasePriceTeamLicense;
                            };
                        });

                        $scope._orgSetup.TotalPeriodInMonth = 1;
                        //if ($scope._selectedLicense.IsIntroductory) {
                        //    if ($scope._orgSetup.NumberOfPlayers > 0) {
                        //        $scope._netCost = $scope._selectedLicense.IntroductoryMonthlyFee;
                        //    }
                        //} else {
                        //    $scope._netCost = ($scope._orgSetup.NumberOfPlayers * $scope._selectedLicense.MonthlyFeePerPlayer);
                        //}
                        $scope._netCost = 0;
                    }
                });
            }

            var calculateWithPackage = function () {
                for (var i = 0; i < $scope._listOfAdditionalProducts.length; i++) {
                    if ($scope._listOfAdditionalProducts[i].Value) {
                        var calcAmount = 0;
                        if ($scope._orgSetup.TotalPeriodInMonth == 1) {
                            calcAmount = $scope._listOfAdditionalProducts[i].MonthlyFee;
                        }
                        if ($scope._orgSetup.TotalPeriodInMonth == 12) {
                            calcAmount = $scope._listOfAdditionalProducts[i].YearlyFee;
                        }
                        $scope._netCost = ($scope._netCost + calcAmount);

                        //if ($scope._netCost > 0) {
                        //    var cCfeePlusTrFee = $scope._calculateFeeTCCR($scope._netCost);
                        //    $scope._totalNetCost = 0;
                        //    $scope._totalNetCost = $scope._netCost + cCfeePlusTrFee;
                        //} else {
                        //    $scope._totalNetCost = 0;
                        //}
                    }
                }
            };

            $scope.calculateNetAmount = function () {

                if ($scope._licenseType == "premium") {
                    if ($scope._orgSetup.NumberOfPlayers != 0 && ($scope._orgSetup.NumberOfPlayers == '' || typeof $scope._orgSetup.NumberOfPlayers == 'undefined')) {
                        $scope._orgSetup.NumberOfPlayers = 10000;
                        return;
                    }
                }
                else {
                    if ($scope._orgSetup.NumberOfTeamLicense != 0 && ($scope._orgSetup.NumberOfTeamLicense == '' || typeof $scope._orgSetup.NumberOfTeamLicense == 'undefined')) {
                        $scope._orgSetup.NumberOfTeamLicense = 100;
                        return;
                    }
                }



                $scope._netCost = 0;

                if ($scope._licenseType == "premium") {
                    if ($scope._orgSetup.NumberOfPlayers > 0) {

                        if (!$scope._selectedLicensePremium.IsIntroductory) {
                            if ($scope._orgSetup.TotalPeriodInMonth == 1) {
                                $scope._netCost = ($scope._orgSetup.NumberOfPlayers * $scope._selectedLicensePremium.MonthlyFeePerPlayer);
                            } else {
                                $scope._netCost = ($scope._orgSetup.NumberOfPlayers * $scope._selectedLicensePremium.YearlyFeePerPlayer);
                            }
                            calculateWithPackage();
                        } else {
                            if ($scope._orgSetup.TotalPeriodInMonth == 1) {
                                $scope._netCost = $scope._selectedLicensePremium.IntroductoryMonthlyFee;
                            } else {
                                $scope._netCost = $scope._selectedLicensePremium.IntroductoryYearlyFee;
                            }
                            calculateWithPackage();
                        }
                    } else {
                        $scope._netCost = 0;
                        calculateWithPackage();
                    }
                }
                else { //For Team License
                    $scope._netCost = 0;
                    if ($scope._orgSetup.NumberOfTeamLicense > 0) {

                        if (!$scope._selectedLicenseTeamlicense.IsIntroductory) {
                            if ($scope._orgSetup.TotalPeriodInMonth == 1) {
                                $scope._netCost = ($scope._orgSetup.NumberOfTeamLicense * $scope._selectedLicenseTeamlicense.MonthlyBasePriceTeamLicense);
                            } else {
                                $scope._netCost = ($scope._orgSetup.NumberOfTeamLicense * $scope._selectedLicenseTeamlicense.YearlyBasePriceTeamLicense);
                            }
                            //  calculateWithPackage();
                        } else {
                            if ($scope._orgSetup.TotalPeriodInMonth == 1) {
                                $scope._netCost = ($scope._orgSetup.NumberOfTeamLicense * $scope._selectedLicenseTeamlicense.MonthlyBasePriceTeamLicense);
                            } else {
                                $scope._netCost = ($scope._orgSetup.NumberOfTeamLicense * $scope._selectedLicenseTeamlicense.YearlyBasePriceTeamLicense);
                            }
                            //  calculateWithPackage();
                        }
                    } else {
                        $scope._netCost = 0;
                        //  calculateWithPackage();
                    }
                }


            };

            var updateRolesStorage = function () {
                API.get('/organization/GetCurrentUserRoles').then(function (data) {
                    if (data.Data && data.Data['ROLELIST']) {
                        localStorage['_Roles'] = JSON.stringify(data.Data);
                    }
                });
            }

            $scope._onSelectPlan = function (licenseTypeId, licenseSubTypeId) {
                $scope._orgSetup.LicenseTypeId = licenseTypeId;
                $scope._orgSetup.LicenseSubTypeId = licenseSubTypeId;
            }

            $scope.handleTrialCase = function () {
                if ($scope._orgSetup.IsUsedAsTrial == 1) {
                    $scope._orgSetup.EffectiveFromDate = dateToday;
                    //$scope._orgSetup.NumberOfPlayers = 20;
                    $scope._orgSetup.TotalPeriodInMonth = 1;
                    //$scope._netCost = 0;
                }
                $scope.calculateNetAmount();
                //else {
                //    $scope.calculateNetAmount();
                //}
            }

            getLicenseDescription();

            var setForIsShowTrialBtn = function () {
                var trueData = global.getMatchedPropertyByProperty($scope._listOfAdditionalProducts, 'Value', true, null);
                if (trueData != null) {
                    $scope.isShowTrialBtn = false;
                } else {
                    $scope.isShowTrialBtn = true;
                }
            };

            /**** Form wizard ****/
            // var orgWizard = new global.customFormWizard();
            $scope._isPayAndActiveSuccess = false;
            $scope.nextOrgWizardForm = function (formNo) {
                if (formNo === 1) {
                    if ($scope._licenseType == "teamlicense" && !($scope._orgSetup.NumberOfTeamLicense > 1) ) {
                        $scope._orgSetup.NumberOfTeamLicense = 1;
                        $scope._netCost = 10;
                    }

                    if (!$scope._isForm1) {
                        $scope._orgSetup.MailingAddress1 = $scope._orgSetup.OrgAddress1;
                        $scope._orgSetup.MailingStateId = $scope._orgSetup.OrgStateId;
                        $scope._orgSetup.MailingCity = $scope._orgSetup.OrgCity;
                        $scope._orgSetup.MailingZipCode = $scope._orgSetup.OrgZipCode;
                        $scope._orgSetup.MailingCountryId = $scope._orgSetup.OrgCountryId;

                        $scope._orgSetup.BillingAddress = $scope._orgSetup.OrgAddress1;
                        $scope._orgSetup.BillingStateId = $scope._orgSetup.OrgStateId;
                        $scope._orgSetup.BillingCity = $scope._orgSetup.OrgCity;
                        $scope._orgSetup.BillingZipCode = $scope._orgSetup.OrgZipCode;
                        $scope._orgSetup.BillingCountryId = $scope._orgSetup.OrgCountryId;
                    }

                    validateOrgSetup();

                }
                else if (formNo === 2) {
                    if (validateLicenseSetup()) {
                        orgWizard.nextPanel();
                    }
                    else {
                        console.log("invalid");
                    }
                    //orgWizard.nextPanel();
                }
                else if (formNo === 3) {
                    if ($scope._licenseType == "teamlicense") {
                        $scope._orgSetup.PPNPackageIds = $scope._listOfAdditionalProductsForTeamLicense.toString();
                    }
                    setForIsShowTrialBtn();
                    if (validateProduct()) {
                        $scope._isForm3 = true;
                        if ($scope._orgSetup.IsPaymentusingPPN === false) {
                            orgWizard.nextPanel(1);

                        } else {
                            orgWizard.nextPanel();
                        }
                    }
                }
                else if (formNo === 4) {
                    //setForIsShowTrialBtn();
                    //trial is allowed for packages also
                    $scope.isShowTrialBtn = true;
                    if (!$scope._orgSetup.IsDirectDeposit) {
                        if (validateMailingInfromation()) {
                            orgWizard.nextPanel();
                        }
                    }
                    else {
                        orgWizard.nextPanel();
                    }
                }
                else if (formNo === 5) {

                    var current = new Date();
                    var days = 30;
                    current.setDate(current.getDate() + days);
                    $scope._plusOneMonthDay = current;
                    $scope._orgSetup.IsTrial = true;
                    $scope._saveOrgWizard();
                }
                else if (formNo === 6) {
                    $scope._payAndActivate = true;
                    $scope._orgSetup.IsTrial = false;
                    $scope._isPayAndActiveSuccess = false;

                    $timeout(function () {
                        $scope._orgSetup.SaveCreditCard = true;
                        $("#saveCreditCrdInfo").prop('checked', true);
                    }, 100);
                    //orgWizard.nextPanel();
                }
                else {
                    $scope._plusOneMonthDay = "";
                    //$scope._isTrial = false;
                    $scope._orgSetup.IsTrial = false;
                    $scope._payAndActivate = false;
                    orgWizard.nextPanel();
                }
            }
            $scope._orgSetup.IsDirectDeposit = true;
            $scope.getIsDirectDeposit = function (val) {
                $scope._orgSetup.IsDirectDeposit = val;
            };

            $scope.prevOrgWizardForm = function (formNo) {
                if (formNo === 5) {
                    if ($scope._orgSetup.IsPaymentusingPPN === false) {
                        orgWizard.prevPanel(1);// parameter in prevPanel() is no of slide to be skipped.. later to be converted into an object
                    }
                    else {
                        orgWizard.prevPanel();
                    }
                } else if (formNo === 7) {
                    $scope._payAndActivate = false;
                }
                else {
                    if ($scope._licenseType == "teamlicense" ) {

                        if (!($scope._orgSetup.NumberOfTeamLicense > 1)){
                            $scope._orgSetup.NumberOfTeamLicense = 1;
                            $scope._netCost = $scope._teamLicenseMonthlyBasePrice;
                        }
                        else {
                            $scope._netCost = $scope._orgSetup.NumberOfTeamLicense * $scope._teamLicenseMonthlyBasePrice;
                        }
                        
                    }
                    orgWizard.prevPanel();
                }
            }

            var validateProduct = function () {
                var isValid = false;
                if ($scope._orgSetup.NumberOfPlayers > 0 || ($scope._licenseType == "teamlicense" && $scope._orgSetup.NumberOfTeamLicense > 0)) {
                    isValid = true;
                } else {
                    for (var i = 0; i < $scope._listOfAdditionalProducts.length; i++) {
                        if ($scope._listOfAdditionalProducts[i].Value == true) {
                            isValid = true;
                        }
                    }
                }
                if (isValid) {
                    return isValid;
                } else {
                    var html = 'Please select at least one product or go back to the pervious page and enter one or more players.';
                    inform.add(html, { "type": "danger", "ttl": 3000, "html": true });
                }
            }

            var validateOrgSetup = function () {
                API.post('/Organization/OrgSetupWizardValidate', $scope._orgSetup, { ShowSuccessMessage: false, InformTimeout: 3000 }).then(function (data) {
                    if (data) {
                        if (data.IsError == false) {
                            orgWizard.nextPanel();
                            $scope._isForm1 = true;
                        }
                    }
                }, function (status) {
                });
            };

            var validateLicenseSetup = function () {

                if ($scope._licenseType == "premium") {
                    $scope._orgSetup.LicenseTypeId = $scope._selectedLicensePremium.LicenseTypeId;
                }
                else {
                    $scope._orgSetup.LicenseTypeId = $scope._selectedLicenseTeamlicense.LicenseTypeId;
                }

                var isValid = true;
                if (!$scope._orgSetup.LicenseTypeId) {
                    isValid = false;
                }
                return isValid;
            }
            var validateMailingInfromation = function () {
                var lstOfMailingInfoValidateMessage = [];
                var isValid = true;
                if (!$scope._orgSetup.MailingZipCode) {
                    isValid = false;
                    lstOfMailingInfoValidateMessage.push('Mailing Zip Code Required.');
                }
                if (!$scope._orgSetup.MailingCountryId) {
                    isValid = false;
                    lstOfMailingInfoValidateMessage.push('Mailing Country Required.');

                }
                if (!$scope._orgSetup.MailingCity) {
                    isValid = false;
                    lstOfMailingInfoValidateMessage.push('Mailing City Required.');
                }
                if (!$scope._orgSetup.MailingAddress1) {
                    isValid = false;
                    lstOfMailingInfoValidateMessage.push('Mailing Address Required.');
                }
                //if (!$scope._orgSetup.MailingApartmentSuite) {
                //    isValid = false;
                //    lstOfMailingInfoValidateMessage.push('Mailing Apartment Suite Required.');
                //}

                if (isValid) {
                    return isValid;
                } else {
                    var html = '';
                    for (var i = 0; i < lstOfMailingInfoValidateMessage.length; i++) {
                        html += lstOfMailingInfoValidateMessage[i] + '<br/>';
                    }
                    inform.add(html, { "type": "danger", "ttl": 3000, "html": true });
                }

            }

            var validateBillingAddressAndCardDetails = function () {
                var isValid = true;

                var billAddressCardDtlValidateMsz = [];

                if (!$scope._orgSetup.CreditCardNumber) {
                    isValid = false;
                    billAddressCardDtlValidateMsz.push('Card Number Required.');
                }

                if (!$scope._orgSetup.CardExpirationMonth) {
                    isValid = false;
                    billAddressCardDtlValidateMsz.push('Expiring Month Required.');

                }
                if (!$scope._orgSetup.CardExpirationYear) {
                    isValid = false;
                    billAddressCardDtlValidateMsz.push('Expiring Year Required.');

                }
                if (!$scope._orgSetup.CardCvv2) {
                    isValid = false;
                    billAddressCardDtlValidateMsz.push('CVC Required.');
                }

                if (!$scope._orgSetup.IsSameAsMailingAddress) {
                    if (!$scope._orgSetup.BillingAddress) {
                        isValid = false;
                        billAddressCardDtlValidateMsz.push('Billing Address Required.');
                    }
                    if (!$scope._orgSetup.CardName) {
                        isValid = false;
                        billAddressCardDtlValidateMsz.push('Card Holder Name Required.');
                    }
                    if (!$scope._orgSetup.BillingCity) {
                        isValid = false;
                        billAddressCardDtlValidateMsz.push('City Required.');
                    }
                    if (!$scope._orgSetup.BillingZipCode) {
                        isValid = false;
                        billAddressCardDtlValidateMsz.push('Zip Code  Required.');
                    }
                }

                if (isValid) {
                    return isValid;
                } else {
                    var html = '';
                    for (var i = 0; i < billAddressCardDtlValidateMsz.length; i++) {
                        html += billAddressCardDtlValidateMsz[i] + '<br/>';
                    }
                    inform.add(html, { "type": "danger", "ttl": 3000, "html": true });
                }
            }

            $scope.getProductDtl = function (item) {
                var calcAmount = 0;
                if ($scope._orgSetup.TotalPeriodInMonth == 1) {
                    calcAmount = item.MonthlyFee;
                }
                if ($scope._orgSetup.TotalPeriodInMonth == 12) {
                    calcAmount = item.YearlyFee;
                }
                if (item.Value) {
                    _listOfAdditionalProducts.push(item.PPNPackageId);
                    $scope._netCost = ($scope._netCost + calcAmount);
                    $scope._additionalProductsTaken += 1;
                } else {
                    var index = _listOfAdditionalProducts.indexOf(item.PPNPackageId);
                    if (index != -1) {
                        _listOfAdditionalProducts.splice(index, 1);
                        $scope._netCost = ($scope._netCost - calcAmount);
                        $scope._additionalProductsTaken -= 1;
                    }
                }
                $scope._orgSetup.PPNPackageIds = _listOfAdditionalProducts.toString();
            }
            var isReload = false;
            var resetRolesAndOrg = function () {
                isReload = true;
                OrgRoleService.getCurrentUserRolesAndSetOrgRole(_orgId, { Reload: false });
                OrgLicenseService.orgLicenseReload({ Reload: false });
            };

            $scope._successPaymentModel = {};

            var _callOrgSetupWizard = function () {
                $scope._isPayAndActiveSuccess = false;
                if ($scope._orgSetup.TotalPeriodInMonth == 1) {
                    $scope._orgSetup.PaymentFrequency = 'Monthly';
                }
                if ($scope._orgSetup.TotalPeriodInMonth == 12) {
                    $scope._orgSetup.PaymentFrequency = 'Yearly';
                }
                if ($scope._licenseType == "teamlicense" && $scope._orgSetup.NumberOfTeamLicense > 0) {
                    $scope._orgSetup.NumberOfPlayers = 1;
                }
                if ($scope._licenseType == "premium") {
                    $scope._orgSetup.NumberOfTeamLicense = 0;
                }
                API.post('/organization/OrgSetupWizard', JSON.stringify($scope._orgSetup)).then(function (data) {
                    $scope._isOrgSetupOnlyNoPaymentDone = false;
                    var data = data.Data;
                    if (data) {
                        //orgsetup success and payment success
                        if (data.PaymentSuccess && data.OrgSetupSuccess) {
                            // if (data.OrgSetupSuccess) {
                            $scope._successPaymentModel = data;
                            $scope._isPayAndActiveSuccess = true;
                            // resetRolesAndOrg();
                            orgWizard.nextPanel();
                        } else {
                            if (data.OrgSetupSuccess && !data.PaymentSuccess) {
                                // resetRolesAndOrg();
                                $scope._orgSetup.OrganizationId = data.OrgId;
                                $scope._orgSetup.BillingAddressId = data.BillingAddressId;
                                if ($scope._orgSetup.IsTrial) {
                                    orgWizard.nextPanel();
                                } else {

                                    $scope._isOrgSetupOnlyNoPaymentDone = true;
                                    orgWizard.nextPanel();
                                }
                            }
                        }
                        resetRolesAndOrg();
                    }

                }, function (data) {
                    $scope._isPayAndActiveSuccess = false;
                    $scope._orgSetup.IsTrial = false;
                    $scope._isOrgSetupOnlyNoPaymentDone = false;
                    var data = data.Data;
                    if (data) {
                        if (data.OrgSetupSuccess && !data.PaymentSuccess) {
                            $scope._orgSetup.OrganizationId = data.OrgId;
                            $scope._orgSetup.BillingAddressId = data.BillingAddressId;
                            // resetRolesAndOrg();
                        }
                    }
                    resetRolesAndOrg();
                });
            };

            //TransactionFee
            $scope.initFeeSummary = function () {
                $scope._feeSummary = {
                    CreditCardFee: 0.00,
                    TransactionFee: 0.00,
                };
            };

            $scope.orgTransactionFeeSetting = [];
            var getGetPPNTransactionFeeSetting = function () {
                API.get("/organization/GetPPNTransactionFee/" + 0).then(function (res) {
                    if (res.Data && res.Data.length) {
                        $scope.orgTransactionFeeSetting = res.Data;
                        try {
                            $scope.orgTransactionFeeSetting.sort(function (a, b) { return a.UptoCost - b.UptoCost });
                        } catch (e) {
                            console.log(e);
                        }
                    }
                });
            }; getGetPPNTransactionFeeSetting();

            $scope._calculateFeeTCCR = function (netCost) {
                $scope.initFeeSummary();
                if ($scope.orgTransactionFeeSetting.length) {
                    var a = $scope.orgTransactionFeeSetting.filter(function (p) { return netCost > p.UptoCost });
                    var len = a.length;
                    if ($scope.orgTransactionFeeSetting.length === a.length) len = len - 1;
                    $scope._feeSummary.TransactionFee = parseFloat($scope.orgTransactionFeeSetting[len].TransactionFee);
                }
                else {
                    $scope._feeSummary.TransactionFee = 0.00;
                }
                var tempTransactionFee = $scope._feeSummary.TransactionFee;
                $scope._feeSummary.CreditCardFee = parseFloat((netCost + tempTransactionFee) * 3.5 / 100) + 0.30;
                var totalFee = $scope._feeSummary.TransactionFee + Math.round($scope._feeSummary.CreditCardFee * 100) / 100;
                return totalFee;
            };

            $scope._saveOrgWizard = function () {
                if (!$scope._orgSetup.IsTrial) {

                    if ($scope._orgSetup.IsSameAsMailingAddress) {
                        $scope._orgSetup.BillingAddress = $scope._orgSetup.MailingAddress1;
                        $scope._orgSetup.BillingCity = $scope._orgSetup.MailingCity;
                        $scope._orgSetup.BillingZipCode = $scope._orgSetup.MailingZipCode;
                        $scope._orgSetup.BillingCountryId = $scope._orgSetup.MailingCountryId;
                        $scope._orgSetup.BillingStateId = $scope._orgSetup.MailingStateId;
                    }

                    if (validateBillingAddressAndCardDetails()) {
                        if (!$scope._orgSetup.chkTermsPolicies) {
                            alert('Please select terms & policies.');
                            return;
                        }

                        if (confirm("Do you want to proceed?")) {
                            _callOrgSetupWizard();
                        }
                    }

                } else {
                    if (confirm("Do you want to continue as 30 days trial?")) {
                        _callOrgSetupWizard();
                    } else {
                        $scope._orgSetup.IsTrial = false;
                        $scope._isPayAndActiveSuccess = false;
                    }
                }
            };
            $scope._listOfAdditionalProducts = [];
            var getAdditionalProducts = function () {
                API.get('/Organization/GetAdditionalProducts').then(function (data) {
                    //$scope._listOfAdditionalProducts = [];
                    $scope._additionalProductsTaken = 0;
                    if (data && data.Data) {
                        $scope._listOfAdditionalProducts = data['Data'];



                        for (var i = 0; i < $scope._listOfAdditionalProducts.length; i++) {
                            $scope._listOfAdditionalProducts[i].Value = false;
                        }

                        angular.forEach($scope._listOfAdditionalProducts, function (item) {
                            if (item.LookUpName == "playermembership" || item.LookUpName == "recruiting") {
                                $scope._listOfAdditionalProductsForTeamLicense.push(item.PPNPackageId);
                            };
                        });

                    }
                });
            }; getAdditionalProducts();

            $scope.gotoHome = function () {
                location.assign(baseURL + "/admin-c#/home");
                setTimeout(function () {
                    location.reload();
                }, 500);
            }

            $scope.gotoOrgSeason = function () {
                location.assign(baseURL + "/admin-c#/orgseasons");
                setTimeout(function () {
                    location.reload();
                }, 500);
            }

            $scope.$watch(
                function ($scope) {
                    return $scope._orgSetup.OrganizationTypeId;
                },
                function (newModel) {
                    if (newModel) {
                        $scope._orgSetup.OrganizationTypeName = global.getMatchedPropertyByProperty($scope._d.OrgTypes, 'Id', newModel, 'Value');
                    }
                }
            );

            $scope.$watch(
                function ($scope) {
                    return $scope._orgSetup.OrgCountryId;
                },
                function (newModel) {
                    if (newModel) {
                        $scope._orgSetup.CountryName = global.getMatchedPropertyByProperty($scope._d.Countries, 'Id', newModel, 'Value');
                    }
                }
            );
            $scope.$watch(
                function ($scope) {
                    return $scope._orgSetup.OrgStateId;
                },
                function (newModel) {
                    if (newModel) {
                        $scope._orgSetup.StateName = global.getMatchedPropertyByProperty($scope._d.States, 'Id', newModel, 'Value');
                    }
                }
            );

            window.onhashchange = function (e) {
                if (isReload) {
                    location.reload();
                }
            };

        }]);

})(angular.module('AdminCoachModuleSPA'));