
(function (module) {

    module.controller('LicenseWizardSetupCtrl', ['$scope', 'API', '$location', '$timeout', 'CommonLookupService', 'inform', '$filter', 'OrgRoleService', 'OrgLicenseService',
    function ($scope, API, $location, $timeout, CommonLookupService, inform, $filter, OrgRoleService, OrgLicenseService) {

        window.document.title = "License Wizard";

        var _orgId = 0;
        if (localStorage['_OrgId'] && localStorage['_OrgId'] !== '0') {
            _orgId = localStorage['_OrgId'];
        }
        var _userType = "";
        if (localStorage._UserType) {
            _userType = localStorage._UserType;
        }
        var initLicenseSetup = function () {
            $scope._licenseSetup = {
                OrganizationId: 0,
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
                OrgLicenseId: '',
                chkTermsPolicies: false,
                CardId: ''
            };
        }
        initLicenseSetup();
        $scope._licenseSetup.IsPaymentusingPPN = true;

        $scope._listOfAdditionalProducts = [];
        $scope._selectedLicense = {};
        $scope._additionalProductsTaken = 0;
        $scope._netCost = 0;
        $scope._isPayAndActiveSuccess = false;

        $scope._d = {
            Countries: [],
            States: [],
        };

        $scope._isPreviousCC = false;
        //$scope._ccInfo = {};

        $scope.validYearLookupForCC = CommonLookupService.validYearLookupForCreditCard();
        var getLicenseDescription = function () {
            API.get("/License/GetLicenseType/" + _userType + "/" + _orgId).then(function (data) {
                $scope._selectedLicense = {};
                if (data && data.Data) {
                    $scope._selectedLicense = data.Data[0];
                    //select default
                    $scope._licenseSetup.LicenseTypeId = $scope._selectedLicense.LicenseTypeId;
                    $scope._licenseSetup.TotalPeriodInMonth = 1;
                    if ($scope._selectedLicense.IsIntroductory) {
                        if ($scope._licenseSetup.NumberOfPlayers > 0) {
                            $scope._netCost = $scope._selectedLicense.IntroductoryMonthlyFee;
                        }
                    } else {
                        $scope._netCost = ($scope._licenseSetup.NumberOfPlayers * $scope._selectedLicense.MonthlyFeePerPlayer);
                    }
                }
            });
        }
        getLicenseDescription();

        var getAdditionalProducts = function () {
            API.get('/Organization/GetAdditionalProducts').then(function (data) {
                $scope._listOfAdditionalProducts = [];
                $scope._additionalProductsTaken = 0;
                if (data && data.Data) {
                    $scope._listOfAdditionalProducts = data['Data'];
                    for (var i = 0; i < $scope._listOfAdditionalProducts.length; i++) {
                        $scope._listOfAdditionalProducts[i].Value = false;
                    }
                }
            });
        };
        getAdditionalProducts();

        var getCountries = function (isInit) {
            API.get("/Values/GetCountry").then(function (data) {
                $scope._d.Countries = data;
                if (isInit) {
                    $scope._licenseSetup.MailingCountryId = $scope._d.Countries[0].Id;
                    $scope._licenseSetup.BillingCountryId = $scope._d.Countries[0].Id;
                    $scope.OnCountryChange(true);
                }
            });
        };
        getCountries(true);

        $scope.OnCountryChange = function (isInit) {
            if ($scope._licenseSetup.MailingCountryId === undefined) {
                return;
            }
            API.get("/Values/GetState/" + $scope._licenseSetup.MailingCountryId).then(function (data) {
                $scope._d.States = data;
                if (isInit) {
                    $scope._licenseSetup.BillingStateId = ($scope._d.States.length > 0) ? $scope._d.States[0].Id : '';
                    $scope._licenseSetup.MailingStateId = ($scope._d.States.length > 0) ? $scope._d.States[0].Id : '';
                }
            });
        };

        var _listOfAdditionalProducts = [];
        $scope.getProductDtl = function (item) {
            var calcAmount = 0;
            if ($scope._licenseSetup.TotalPeriodInMonth == 1) {
                calcAmount = item.MonthlyFee;
            }
            if ($scope._licenseSetup.TotalPeriodInMonth == 12) {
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
            $scope._licenseSetup.PPNPackageIds = _listOfAdditionalProducts.toString();
        }

        var calculateWithPackage = function () {
            for (var i = 0; i < $scope._listOfAdditionalProducts.length; i++) {
                if ($scope._listOfAdditionalProducts[i].Value) {
                    var calcAmount = 0;
                    if ($scope._licenseSetup.TotalPeriodInMonth == 1) {
                        calcAmount = $scope._listOfAdditionalProducts[i].MonthlyFee;
                    }
                    if ($scope._licenseSetup.TotalPeriodInMonth == 12) {
                        calcAmount = $scope._listOfAdditionalProducts[i].YearlyFee;
                    }
                    $scope._netCost = ($scope._netCost + calcAmount);
                }
            }
        };

        $scope.calculateNetAmount = function () {

            if ($scope._licenseSetup.NumberOfPlayers != 0 && ($scope._licenseSetup.NumberOfPlayers == '' || typeof $scope._licenseSetup.NumberOfPlayers == 'undefined')) {
                $scope._licenseSetup.NumberOfPlayers = 10000;
                return;
            }

            $scope._netCost = 0;
            if ($scope._licenseSetup.NumberOfPlayers > 0) {
                if (!$scope._selectedLicense.IsIntroductory) {
                    if ($scope._licenseSetup.TotalPeriodInMonth == 1) {
                        $scope._netCost = ($scope._licenseSetup.NumberOfPlayers * $scope._selectedLicense.MonthlyFeePerPlayer);
                    } else {
                        $scope._netCost = ($scope._licenseSetup.NumberOfPlayers * $scope._selectedLicense.YearlyFeePerPlayer);
                    }
                    calculateWithPackage();
                } else {
                    if ($scope._licenseSetup.TotalPeriodInMonth == 1) {
                        $scope._netCost = $scope._selectedLicense.IntroductoryMonthlyFee;
                    } else {
                        $scope._netCost = $scope._selectedLicense.IntroductoryYearlyFee;
                    }
                    calculateWithPackage();
                }
            } else {
                $scope._netCost = 0;
                calculateWithPackage();
            }
        };

        /**** Form wizard ****/
        var orgWizard = new global.customFormWizard();
        var validateProduct = function () {
            var isValid = false;
            if ($scope._licenseSetup.NumberOfPlayers > 0) {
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
        var validateMailingInfromation = function () {
            var lstOfMailingInfoValidateMessage = [];
            var isValid = true;
            if (!$scope._licenseSetup.MailingZipCode) {
                isValid = false;
                lstOfMailingInfoValidateMessage.push('Mailing Zip Code Required.');
            }
            if (!$scope._licenseSetup.MailingCountryId) {
                isValid = false;
                lstOfMailingInfoValidateMessage.push('Mailing Country Required.');
            }
            if (!$scope._licenseSetup.MailingCity) {
                isValid = false;
                lstOfMailingInfoValidateMessage.push('Mailing City Required.');
            }
            if (!$scope._licenseSetup.MailingAddress1) {
                isValid = false;
                lstOfMailingInfoValidateMessage.push('Mailing Address Required.');
            }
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

            if (!$scope._licenseSetup.CreditCardNumber) {
                isValid = false;
                billAddressCardDtlValidateMsz.push('Card Number Required.');
            }

            if (!$scope._licenseSetup.CardExpirationMonth) {
                isValid = false;
                billAddressCardDtlValidateMsz.push('Expiring Month Required.');

            }
            if (!$scope._licenseSetup.CardExpirationYear) {
                isValid = false;
                billAddressCardDtlValidateMsz.push('Expiring Year Required.');

            }
            if (!$scope._licenseSetup.CardCvv2) {
                isValid = false;
                billAddressCardDtlValidateMsz.push('CVC Required.');
            }

            if (!$scope._licenseSetup.IsSameAsMailingAddress) {
                if (!$scope._licenseSetup.BillingAddress) {
                    isValid = false;
                    billAddressCardDtlValidateMsz.push('Billing Address Required.');
                }
                if (!$scope._licenseSetup.CardName) {
                    isValid = false;
                    billAddressCardDtlValidateMsz.push('Card Holder Name Required.');
                }
                if (!$scope._licenseSetup.BillingCity) {
                    isValid = false;
                    billAddressCardDtlValidateMsz.push('City Required.');
                }
                if (!$scope._licenseSetup.BillingZipCode) {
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
        };

        $scope._licenseSetup.IsDirectDeposit = true;
        $scope.getIsDirectDeposit = function (val) {
            $scope._licenseSetup.IsDirectDeposit = val;
        };

        $scope.nextOrgWizardForm = function (formNo) {

            if (formNo === 1) {
                orgWizard.nextPanel();
            }
            else if (formNo === 2) {
                if (validateProduct()) {
                    if ($scope._licenseSetup.IsPaymentusingPPN === false) {
                        orgWizard.nextPanel(1);
                    } else {
                        orgWizard.nextPanel();
                    }
                }
            }
            else if (formNo === 3) {
                $timeout(function () {
                    $scope._licenseSetup.SaveCreditCard = true;
                }, 100);

                if (!$scope._licenseSetup.IsDirectDeposit) {
                    if (validateMailingInfromation()) {
                        orgWizard.nextPanel();
                    }
                }
                else {
                    orgWizard.nextPanel();
                }
            }
            else if (formNo === 4) {
                orgWizard.nextPanel();
            }
            else if (formNo === 5) {
                $scope._saveOrgWizard();
            }
            else if (formNo === 6) {
                $scope._payAndActivate = true;
                $scope._licenseSetup.IsTrial = false;
                $scope._isPayAndActiveSuccess = false;
            }
            else {
                orgWizard.nextPanel();
            }
        }

        $scope.prevOrgWizardForm = function (formNo) {
            if (formNo == 7) {
                $scope._payAndActivate = false;
            } else if(formNo == 5) {
                if($scope._licenseSetup.IsPaymentusingPPN)
                {
                    orgWizard.prevPanel();
                } else {
                    orgWizard.prevPanel(1);
                }
            } else {
                orgWizard.prevPanel();
            }
        };

        //var getCurrentOrgLicense = function () {
        //    API.getWithParams("/License/OrganizationActiveLicense/" + _orgId).then(function (data) {
        //        if (data && data.Data) {
        //            var data = data.Data;
        //            if (data) {
        //                if (data.IsTrial || data.LicenseTypeLookUpName == 'basic' || data.LicenseTypeLookUpName == 'Basic') {
        //                    $('#upgradeLicenseShowHide').show();
        //                } else {
        //                    $('#upgradeLicenseShowHide').hide();
        //                }
        //                if (data.IsTrial) {
        //                    $('.ppn-float-notification-wrapper').show();
        //                } else {
        //                    $('.ppn-float-notification-wrapper').hide();
        //                }
        //            }
        //        }
        //    });
        //};

        var resetRolesAndOrg = function () {
            OrgRoleService.getCurrentUserRolesAndSetOrgRole(_orgId);
            OrgLicenseService.hideShowIsTrailLicenseNotification(_orgId);
            OrgLicenseService.orgLicenseReload({ Reload: false });
        };

        var _callLicenseSetupWizard = function () {
            $scope._isPayAndActiveSuccess = false;
            if ($scope._licenseSetup.TotalPeriodInMonth == 1) {
                $scope._licenseSetup.PaymentFrequency = 'Monthly';
            }
            if ($scope._licenseSetup.TotalPeriodInMonth == 12) {
                $scope._licenseSetup.PaymentFrequency = 'Yearly';
            }
            $scope._licenseSetup.OrganizationId = _orgId;
            if ($scope._isPreviousCC) {
                //$scope._licenseSetup.CardId = $scope._ccInfo.Id;
                $scope._licenseSetup.CardId = $scope.selectedCC.CardId;
            } else {
                $scope._licenseSetup.CardId = '';
            }
            $scope._licenseSetup.LicenseAmount = $filter('number')($scope._netCost, 2).replace(',', '');
            
            API.post('/License/SaveOrgLicenseWithPackage', JSON.stringify($scope._licenseSetup)).then(function (data) {
                var data = data.Data;
                if (data) {
                    //orgsetup success and payment success
                    if (data.PaymentSuccess) {
                        // if (data.OrgSetupSuccess) {
                        $scope._successPaymentModel = data;
                        $scope._isPayAndActiveSuccess = true;
                        resetRolesAndOrg();
                        orgWizard.nextPanel();
                    } else {
                        if (!data.PaymentSuccess) {
                            resetRolesAndOrg();
                            $scope._licenseSetup.BillingAddressId = data.BillingAddressId;
                            if (data.OrgLicenseId && data.OrgLicenseId != '0') {
                                $scope._licenseSetup.OrgLicenseId = data.OrgLicenseId;
                            }
                        }

                        if (data.AlreadyHaveOrgLicense) {
                            $timeout(function () {
                                location.assign(baseURL + "/admin-c#/billing");
                                location.reload();
                            }, 3000);
                        }
                    }
                }
            }, function (data) {
                $scope._isPayAndActiveSuccess = false;
                var data = data.Data;
                if (data) {
                    if (!data.PaymentSuccess) {
                        $scope._licenseSetup.BillingAddressId = data.BillingAddressId;
                        if (data.OrgLicenseId && data.OrgLicenseId != '0') {
                            $scope._licenseSetup.OrgLicenseId = data.OrgLicenseId;
                        }
                        resetRolesAndOrg();
                    }
                    if (data.AlreadyHaveOrgLicense) {
                        $timeout(function () {
                            location.assign(baseURL + "/admin-c#/billing");
                            location.reload();
                        }, 3000);
                    }
                }
            });
        };

        $scope._saveLicenseWizard = function () {
            if ($scope._licenseSetup.IsSameAsMailingAddress) {
                $scope._licenseSetup.BillingAddress = $scope._licenseSetup.MailingAddress1;
                $scope._licenseSetup.BillingCity = $scope._licenseSetup.MailingCity;
                $scope._licenseSetup.BillingZipCode = $scope._licenseSetup.MailingZipCode;
                $scope._licenseSetup.BillingCountryId = $scope._licenseSetup.MailingCountryId;
                $scope._licenseSetup.BillingStateId = $scope._licenseSetup.MailingStateId;
            }

            if ($scope._isPreviousCC) {
                if (!$scope._licenseSetup.chkTermsPolicies) {
                    alert('Please select terms & policies.');
                    return;
                }
                if (confirm("Do you want to proceed?")) {
                    _callLicenseSetupWizard();
                }
            } else {
                if (validateBillingAddressAndCardDetails()) {
                    if (!$scope._licenseSetup.chkTermsPolicies) {
                        alert('Please select terms & policies.');
                        return;
                    }
                    if (confirm("Do you want to proceed?")) {
                        _callLicenseSetupWizard();
                    }
                }
            }
        };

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

        $scope._orgCardList = [];
        $scope.selectedCC = {
            CardId: ""
        };
        var getUserCreditCardInfo = function () {
            API.get("/License/OrgCardNumberGet/" + _orgId + "/false").then(function (data) {
                if (data.Data && data.Data.length) {
                    $scope._orgCardList = data.Data;
                    $scope._isPreviousCC = true;
                    $scope.selectedCC.CardId = OrgLicenseService.getPrimaryCreditCard(data.Data).Id;
                } else {
                    $scope._isPreviousCC = false;
                    $scope._orgCardList = [];
                }
            });
        }
        getUserCreditCardInfo();

        $scope.showHideCreditCardBtn = function (str) {
            if (str == 'New') {
                $scope._isPreviousCC = false;
            } else {
                $scope._isPreviousCC = true;
            }
        };

    }]);

})(angular.module('AdminCoachModuleSPA'));