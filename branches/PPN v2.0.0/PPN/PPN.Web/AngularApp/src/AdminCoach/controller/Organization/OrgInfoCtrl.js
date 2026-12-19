
(function (module) {


    module.controller('OrgInfoCtrl', ['$scope', 'API', 'FileReaderJS', '$upload', '$location', '$window', '$timeout',
    function ($scope, API, FileReaderJS, $upload, $location, $window, $timeout) {

        $window.document.title = "Organization Setup";
        var path = $location.search();
        var _orgId = 0;

        try {
            _orgId = path.orgid;
        } catch (e) {
            console.log(e);
        }

        if (localStorage['_OrgId'] && localStorage['_OrgId'] !== '0') {
            _orgId = parseInt(localStorage['_OrgId']);
        }
        
        $scope._myUserId = localStorage._UserId;

        $scope._d = {
            OrgTypes: [],
            Countries: [],
            States: [],
            Sports: [],
            TimezoneList: []
        };

        $scope.isCountryDisabled = false;
        $scope.isDisplayText = true;
        $scope.orgBrandImg = '';

        $scope._orgInfo = {
            OrganizationId: 0,
            OrganizationName: '',
            OrganizationTypeId: '',
            ProfilePhoto: '',
            EmailAddress: '',
            TaxID: '',
            SportsId: '',
            StreetNumber: '',
            StreetAdderss: '',
            Zip: '',
            City: '',
            StateId: '',
            CountryId: '',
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
            PPNDomain:''

        };

        var dummyOrgLogoURL = baseURL + '/Content/images/dummy-org-img.jpg';

        var getOrganizationLookup = function (isInit) {
            API.get('/CommonLookup/GetGeneralLookupJSON/ORGANIZATIONTYPE').then(function (data) {
                if (data !== null && data !== undefined) {
                    $scope._d.OrgTypes = data.ORGANIZATIONTYPE;
                    if (isInit && $scope._d.OrgTypes.length > 0) {
                        $scope._orgInfo.OrganizationTypeId = $scope._d.OrgTypes[0].Id;
                    }
                }
            });
        };

        var getTimezoneLookup = function (isInit) {
            API.get('/CommonLookup/GetGeneralLookupJSON/PPNTIMEZONE').then(function (data) {
                if (data) {

                    $scope._d.TimezoneList = data.PPNTIMEZONE;
                }
            });
        };

        getTimezoneLookup();

        var getSportsType = function (isInit) {

            API.get('/SportsType').then(function (data) {
                $scope._d.Sports = data;
                if (isInit) {
                    $scope._orgInfo.SportsId = ($scope._d.Sports.length > 0) ? $scope._d.Sports[0].Id : '';
                }
            });
        };

        var getCountries = function (isInit) {

            API.get("/Values/GetCountry").then(function (data) {
                $scope._d.Countries = data;
                if (isInit) {
                    $scope._orgInfo.CountryId = $scope._d.Countries[0].Id;
                    $scope.OnCountryChange(true);
                }
                //$scope.isCountryDisabled = true;
            });
        };

        // quick fix for default sports from profile
        var getCoachPublicProfile = function () {
            API.get('/CoachProfile/GetBasicInitialInfo').then(function (data) {
                $scope._orgInfo.SportsId = data.SportsId;
            });
        };

        var loadOrgInformations = function () {

            API.get('/organization/getinfo/' + _orgId, { ShowLoader: true }).then(function (data) {

                if (data !== undefined && data !== null) {

                    $scope._orgInfo = data;
                    if ($scope._orgInfo.ProfilePhoto != null && $scope._orgInfo.ProfilePhoto != '') {
                        $scope.orgLogo = $scope._orgInfo.ProfilePhoto;
                    }
                    else {
                        $scope.orgLogo = dummyOrgLogoURL;
                    }

                    if ($scope._orgInfo.BrandImage) {
                        $scope.orgBrandImg = $scope._orgInfo.BrandImage;
                    }
                    else {
                        $scope.orgBrandImg = '';
                    }

                    // $scope._orgInfo.ProfilePhoto = '';
                    getOrganizationLookup(false);
                    getCountries(false);
                    getSportsType(false);
                    $scope.OnCountryChange(false);
                }
                else {
                    $scope._orgInfo.ProfilePhoto = '';
                    $scope.orgLogo = dummyOrgLogoURL;
                    $scope.orgBrandImg = '';
                    getOrganizationLookup(true);
                    getCountries(true);
                    getSportsType(true);
                }
                $scope.orgLogo = $scope.orgLogo + '?p=' + (new Date()).getMilliseconds();
                if ($scope.orgBrandImg !== '') {
                    $scope.orgBrandImg = $scope.orgBrandImg + '?p=' + (new Date()).getMilliseconds();;
                }

            }, function (data) {
                $scope._orgInfo.ProfilePhoto = '';
                $scope.orgLogo = dummyOrgLogoURL;
                $scope.orgBrandImg = '';
                getCountries(true);
                getSportsType(true);

            });

        };

        $scope.OnCountryChange = function (isInit) {
            if ($scope._orgInfo.CountryId === undefined) {
                return;
            }
            API.get("/Values/GetState/" + $scope._orgInfo.CountryId).then(function (data) {
                $scope._d.States = data;
                if (isInit) {
                    $scope._orgInfo.StateId = ($scope._d.States.length > 0) ? $scope._d.States[0].Id : '';
                }
            });
        };

        // Organization brand image upload
        $scope.brandImg = ''
        $scope.croppedBrandImg = '';
        $scope.uploadBrandImg = function () {
            if ($scope.croppedBrandImg.length > 999) {
                $scope.orgBrandImg2 = $scope.croppedBrandImg;
                global.slideModalShow('#OrgBrandImgSlider', '.page-header', 'M');
                $('#OrgBrandImgSlider.popupSlide').removeAttr('size');
            }
        }

        //var onBrandImgFileSelect = function (evt) {
        //    var file = evt.currentTarget.files[0];
        //    if (window.FileReader) {
        //        var reader = new FileReader();
        //        reader.onload = function (evt) {
        //            $scope.$apply(function ($scope) {
        //                $scope.brandImg = evt.target.result;
        //            });
        //        };
        //        reader.readAsDataURL(file);
        //    }
        //    else {
        //        //For safari and lower browsers
        //        FileReaderJS.convertToBase64String($upload, file, $scope, 'brandImg');
        //    }
        //};
        //angular.element(document.querySelector('#brandImgFileInput')).on('change', onBrandImgFileSelect);

        $('input[type=file]#brandImgFileInput').on('change', function (evt) {
            var file = evt.currentTarget.files[0];
            if (window.FileReader) {
                var reader = new FileReader();
                reader.onload = function (evt) {
                    $scope.$apply(function ($scope) {
                        $scope.brandImg = evt.target.result;
                    });
                };
                reader.readAsDataURL(file);
            }
            else {
                //For safari and lower browsers
                FileReaderJS.convertToBase64String($upload, file, $scope, 'brandImg');
            }
        });


        var resetLogo = function () {
            API.get('/organization/GetCurrentUserRoles').then(function (d) {
                if (d.Data && d.Data['ROLELIST']) {
                    localStorage['_Roles'] = JSON.stringify(d.Data);
                }
                var rolelist = d.Data['ROLELIST'];
                var org = global.getMatchedPropertyByProperty(rolelist, 'OrganizationId', _orgId, null);
                if (org) {
                    localStorage['_OrgLogo'] = org['OrganiztionLogo'] ? org['OrganiztionLogo'] : "";
                    global.reSetOrgLogo();
                }
            });
        };


        $scope.saveOrgInfo = function () {

            if ($scope.orgLogo2.length > 999) {
                $scope._orgInfo.ProfilePhoto = $scope.orgLogo2.substring($scope.orgLogo2.indexOf('base64') + 7);
            }
            else {
                $scope._orgInfo.ProfilePhoto = '';
            }

            if ($scope.orgBrandImg2.length > 999) {
                $scope._orgInfo.BrandImage = $scope.orgBrandImg2.substring($scope.orgBrandImg2.indexOf('base64') + 7);
            }
            else {
                $scope._orgInfo.BrandImage = '';
            }

            if ($scope._orgInfo.PhoneNumber) {
                $scope._orgInfo.PhoneNumber = global.removeSpecialCharsFromNumber($scope._orgInfo.PhoneNumber);
            }

           // $scope._orgInfo.PPNDomain = "ppnsports_" + (new Date).getTime().toString();

            API.post('/organization/saveinfo', JSON.stringify($scope._orgInfo)).then(function (data) {
                $scope.img = '';
                $scope.croppedImage = '';
                localStorage['_GoverningOrg'] = $scope._orgInfo['GoverningOrganization'];
                if (!localStorage['_OrgId'] || localStorage['_OrgId'] == '0') {
                    localStorage['_Roles'] = JSON.stringify(data);
                    var rolelist = data['ROLELIST'];

                    if (rolelist.length > 0) {
                        var org = global.getMatchedPropertyByProperty(rolelist, 'IsPrimary', true, null);
                        if (org !== null) {
                            //Load primary organization
                            localStorage['_OrgId'] = org['OrganizationId'];
                            localStorage['_GoverningOrg'] = org['GoverningOrganization'];
                            localStorage['_OrgTimezone'] = org['TimeZone'];
                            localStorage['_OrgSportsId'] = org['SportsId'];
                            localStorage['_OrgSportsName'] = org['SportsLookupName'];
                            localStorage['_IsParentOrg'] = selectedOrg['IsParentOrg'];
                            localStorage['_OrgLogo'] = org['OrganiztionLogo'] ? org['OrganiztionLogo'] : "";
                            localStorage['_OrgTypeLookupName'] = org['OrgTypeLookupName'];


                            $.get(baseURL + '/User/SetOrgRole/' + org['RoleName']).success(function (data) {
                                location.assign(baseURL + '/admin-c#/organization?orgid=' + localStorage['_OrgId']);
                                setTimeout(function () {
                                    location.reload();
                                }, 1000);
                            });
                        }
                    }
                }
                else {
                    try {
                        var isReloadRequired = false;
                        var tempRoles = JSON.parse(localStorage['_Roles']);
                        var len = tempRoles['ROLELIST'].length;
                        for (var i = 0; i < len; i++) {
                            if (tempRoles['ROLELIST'][i].OrganizationId == localStorage._OrgId) {

                                isReloadRequired = (tempRoles['ROLELIST'][i].TimeZone !== $scope._orgInfo.TimeZone) ||
                                    (tempRoles['ROLELIST'][i].OrganizationName !== $scope._orgInfo.OrganizationName) ||
                                    (tempRoles['ROLELIST'][i].GoverningOrganization !== $scope._orgInfo.GoverningOrganization);

                                tempRoles['ROLELIST'][i].TimeZone = $scope._orgInfo.TimeZone;
                                tempRoles['ROLELIST'][i].OrganizationName = $scope._orgInfo.OrganizationName;
                                tempRoles['ROLELIST'][i].GoverningOrganization = $scope._orgInfo.GoverningOrganization;
                            }
                        }

                        if (isReloadRequired) {
                            localStorage['_OrgTimezone'] = $scope._orgInfo.TimeZone;
                            //localStorage['_OrgLogo'] = $scope._orgInfo['ProfilePhoto'];
                            localStorage._Roles = JSON.stringify(tempRoles);
                            location.reload();
                        }
                        else {
                            loadOrgInformations();
                        }

                    } catch (e) {

                    }
                }

                $timeout(function () {
                    resetLogo();
                }, 1000);

                global.slideModalShow('#editCoachOrganizationInfoSlider', '.page-header', 'L');
                $('#editCoachOrganizationInfoSlider.popupSlide').removeAttr('size');
                $("#accordion").show();
            });
        };




        // Organization logo upload
        $scope.img = ''
        $scope.croppedImage = '';
        $scope.uploadImage = function () {
            if ($scope.croppedImage.length > 999) {
                $scope.orgLogo2 = $scope.croppedImage;
                global.slideModalShow('#OrgLogoImageSlider', '.page-header', 'S');
                $('#OrgLogoImageSlider.popupSlide').removeAttr('size');
            }
        }

        //var handleFileSelect = function (evt) {
        //    var file = evt.currentTarget.files[0];
        //    if (window.FileReader) {
        //        var reader = new FileReader();
        //        reader.onload = function (evt) {
        //            $scope.$apply(function ($scope) {
        //                $scope.img = evt.target.result;
        //            });
        //        };
        //        reader.readAsDataURL(file);
        //    }
        //    else {
        //        //For safari and lower browsers
        //        FileReaderJS.convertToBase64String($upload, file, $scope, 'img');
        //    }
        //};
        //angular.element(document.querySelector('#fileInput')).on('change', handleFileSelect);

        $('input[type=file]#fileInputOrgLogo').on('change', function (evt) {
            var file = evt.currentTarget.files[0];
            if (window.FileReader) {
                var reader = new FileReader();
                reader.onload = function (evt) {
                    $scope.$apply(function ($scope) {
                        $scope.img = evt.target.result;
                    });
                };
                reader.readAsDataURL(file);
            }
            else {
                //For safari and lower browsers
                FileReaderJS.convertToBase64String($upload, file, $scope, 'img');
            }
        });

        $scope.openEditSlider = function () {

            //$scope.orgLogo2 = $scope.orgLogo;
            //$scope.orgBrandImg2 = $scope.orgBrandImg;
            //global.slideModalShow('#editCoachOrganizationInfoSlider', '.page-header', 'L');
            //admin-c#/orgsetupwizard         

            location.assign(baseURL + '/admin-c#/orgsetupwizard');
        };


        $scope.openEditSliderInOrg = function () {
            $scope.orgLogo2 = $scope.orgLogo;
            $scope.orgBrandImg2 = $scope.orgBrandImg;
            global.slideModalShow('#editCoachOrganizationInfoSlider', '.page-header', 'L');
        };


        $scope.editCoachOrganizationInfoSliderCloseBtn = function () {
            global.slideModalShow('#editCoachOrganizationInfoSlider', '.page-header', 'L');
            $('#editCoachOrganizationInfoSlider.popupSlide').removeAttr('size');
        };
        $scope.editCoachOrganizationInfoSliderCompExp = function () {
            global.slideModalMinMax('#editCoachOrganizationInfoSlider', '.page-header', 'L');
        };


        $scope.OpenOrgLogoUploadSlider = function () {
            $scope.img = '';
            $scope.croppedImage = ' ';
            global.slideModalShow('#OrgLogoImageSlider', '.page-header', 'S');
            $("#fileInputOrgLogo").replaceWith($("#fileInputOrgLogo").val('').clone(true));

        };

        $scope.OpenOrgBrandImgUploadSlider = function () {
            $scope.brandImg = ''
            $scope.croppedBrandImg = ' ';
            global.slideModalShow('#OrgBrandImgSlider', '.page-header', 'S');
            $("#brandImgFileInput").replaceWith($("#brandImgFileInput").val('').clone(true));

        };
        //$scope.OrgBrandImgSliderCompExp = function () {
        //    alert(3232);
        //    global.slideModalMinMax('#OrgBrandImgSlider', '.page-header', 'M');
        //};
        $scope.OrgBrandImgSliderCloseBtn = function () {
            global.slideModalShow('#OrgBrandImgSlider', '.page-header', 'S');
            $('#OrgBrandImgSlider.popupSlide').removeAttr('size');
        };
        $scope.OrgBrandImgSliderCompExp = function () {
            global.slideModalMinMax('#OrgBrandImgSlider', '.page-header', 'S');
        };

        $scope.OrgLogoImageSliderCloseBtn = function () {
            global.slideModalShow('#OrgLogoImageSlider', '.page-header', 'S');
            $('#OrgLogoImageSlider.popupSlide').removeAttr('size');
        };
        $scope.OrgLogoImageSliderCompExp = function () {
            global.slideModalMinMax('#OrgLogoImageSlider', '.page-header', 'S');
        };

        //Initially load org informations
        if (_orgId && _orgId !== '0') {
            loadOrgInformations();
            $scope.isDisplayText = true;
        }
        else {

            $scope.isDisplayText = false;
            $scope._orgInfo.ProfilePhoto = '';
            $scope.orgLogo = dummyOrgLogoURL;
            $scope.orgBrandImg = dummyOrgLogoURL;
            getCoachPublicProfile();
            getCountries(true);
            getSportsType(false);
            getOrganizationLookup(true);
        }

        function callkendoPanelBar() {
            setTimeout(function () {
                $("#panelbar").kendoPanelBar();
            }, 2000);
        }; callkendoPanelBar();
        global.sliderResize();
    }]);


    module.controller('OrgCreditCardCaptureCtrl', ['$scope', 'API', 'dialogService', 'alertService', 'localStorageService', 'CommonLookupService',
   function ($scope, API, dialogService, alertService, localStorageService, CommonLookupService) {

       var _orgId = localStorageService.getOrgId();
       var _myUserId = localStorageService.userId;

       $scope._orgCardList = [];
       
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
               "OrganizationId": _orgId,
               "BillingAddressId": '',
               "IsPrimary": true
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

       var getOrgCreditCardInfo = function () {
           API.get("/License/OrgCardNumberGet/" + _orgId + "/false").then(function (data) {
               if (data.Data && data.Data.length) {
                   $scope._orgCardList = data.Data;
               }
               else {
                   $scope._orgCardList = [];
               }
           });
       }

       if (_orgId > 0) {
           getOrgCreditCardInfo();
       }

       $scope._addNewCreditCard = function (cc) {
           getAddressList(true);
           if (cc) {
               $scope._ccInfoNew = {};
               $scope._ccInfoNew.Id = cc.Id;
               $scope._ccInfoNew.CardType = cc.CardType;
               $scope._ccInfoNew.CardName = cc.CardName;
               $scope._ccInfoNew.CardNumber = "";
               $scope._ccInfoNew.MaskedCreditCardNumber = "";
               $scope._ccInfoNew.CardCvv2 = "";
               $scope._ccInfoNew.CardExpirationMonth = ""; //$scope._ccInfo.CardExpirationMonth;
               $scope._ccInfoNew.CardExpirationYear = ""; //parseInt($scope._ccInfo.CardExpirationYear);
               $scope._ccInfoNew.UserId = _myUserId;
               $scope._ccInfoNew.OrganizationId = _orgId;
               $scope._ccInfoNew.BillingAddressId = cc.BillingAddressId;
               $scope._ccInfoNew.IsPrimary = cc.IsPrimary;
           }
           else {
               initCardDetail();
           }
           global.slideModalShow('#OrgCreditCardUpdateSlider', '.page-header', 'S');
       }

       $scope._orgCreditCardCapture = function () {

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
               OrganizationId: _orgId,
               BillingAddressId: $scope._ccInfoNew.BillingAddressId,
               IsPrimary: $scope._ccInfoNew.IsPrimary
           };
           API.post("/License/OrgCardNumberUpdate", JSON.stringify(saveObj)).then(function (data) {
               getOrgCreditCardInfo();
               global.slideModalShow('#OrgCreditCardUpdateSlider', '.page-header', 'S');
           });
       }

       $scope._setOrgCardPrimary = function (cardId) {
           dialogService.showDialog("Confirmation", "Do you want to use this card as primary card for this organization?").then(function (res) {
               API.post("/License/SetOrgCardNumberAsPrimary/" + cardId).then(function (data) {
                   getOrgCreditCardInfo();
               });
           });           
       }

       $scope._deleteCreditCardInfo = function (cc) {
           if (cc.Id > 0) {
               dialogService.showDialog("Delete Confirmation", "Do you want to delete this information?")
               .then(function (res) {
                   API.delete("/License/CardNumberDelete/" + cc.Id).then(function (data) {
                       getOrgCreditCardInfo();
                   });
               })
           }
           else {
               alertService.showDialog("Error", "Credit Card not found.")
           }
       }

       $scope.OrgCreditCardUpdateSliderCloseBtn = function () {
           global.slideModalShow('#OrgCreditCardUpdateSlider', '.page-header', 'S');
           $('#OrgCreditCardUpdateSlider.popupSlide').attr('size', '');
       }

       $scope.OrgCreditCardUpdateSliderCompExp = function () {
           global.slideModalMinMax('#OrgCreditCardUpdateSlider', '.page-header', 'S');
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