
(function (module) {

    module.controller('OrganizationProfileSliderCtrl', ['$scope', '$compile', 'API', '$http', '$window', '$timeout', '$rootScope', function ($scope, $compile, API, $http, $window, $timeout, $rootScope) {

        $scope.isShowPlayingCatogery = false;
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
            OrgFooter: ''
        };
        $scope._ListOfEventsArray = [];
        $scope._eventDetail = {};
        $scope._signUpRequired = {};
        $scope._showBrandImg = true;
        var token = localStorage._Token;
        var dummyOrgLogoURL = baseURL + '/WebContent/assets/images/logo-sm.png';
        //var dummyOrgLogoURL = baseURL + '/Content/images/dummy-org-img.jpg';
        var dummyOrgBrandImageURL = baseURL + '/WebContent/assets/images/slider/Slider3G.jpg';
        $scope.isUserLoggedIn = false;


        var loadOrgInformations = function (orgId) {
            API.get('/OrgPublic/GetInfoByOrgId/' + orgId, { ShowLoader: true }).then(function (data) {

                $scope._orgInfo = data.Data;
                //$scope._orgInfo.ProfilePhoto = '';
                if ($scope._orgInfo.ProfilePhoto && $scope._orgInfo.ProfilePhoto != '' && $scope._orgInfo.ProfilePhoto != null) {
                    $scope.orgLogo = $scope._orgInfo.ProfilePhoto;
                } else {
                    $scope.orgLogo = dummyOrgLogoURL;
                }
                if ($scope._orgInfo.BrandImage && $scope._orgInfo.BrandImage != '' && $scope._orgInfo.BrandImage != null) {
                    $scope._showBrandImg = true;
                    $scope.orgBrandImage = $scope._orgInfo.BrandImage;
                }
                else if ($scope._orgInfo.PrimaryColor !== '' && $scope._orgInfo.PrimaryColor !== null) {
                    $scope._showBrandImg = false;
                }
                else {
                    $scope._showBrandImg = true;
                    $scope.orgBrandImage = dummyOrgBrandImageURL;
                }
                getEventsList();
            }, function (data) {
                $scope._orgInfo.ProfilePhoto = '';
                $scope.orgLogo = dummyOrgLogoURL;
                setTimeout(function () {
                    location.assign(baseURL);
                }, 2000);
            });
        };
        // loadOrgInformations();




        var EventTypeArrayModel = [
            {
                EventTypeName: '',
                EventList: [],
            },
                {
                    EventTypeName: '',
                    EventList: [],
                }
        ];
        var getEventsList = function () {
            $scope._ListOfEventsArray = [];
            var detailParams = {
                OrgId: $scope._orgInfo.OrganizationId,
                filterByTitle: '',
                filterByStartDate: new moment().format('MM/DD/YYYY'),
                filterByEndDate: new moment().add(3, 'months').format('MM/DD/YYYY'),
                userTimezone: global.userTimezoneOffset,
                filterByEvaluation: '',
                programType: '',
            };
            if ($scope._orgInfo.OrganizationId && $scope._orgInfo.OrganizationId != 0 && $scope._orgInfo.OrganizationId != '0' && $scope._orgInfo.OrganizationId != null && $scope._orgInfo.OrganizationId != '') {
                detailParams.OrgId = $scope._orgInfo.OrganizationId;
            }
            API.getWithParams('/OrgPublic/GetEventList', detailParams).then(function (data) {
                if (data.Data && data.Data.length) {
                    $scope._ListOfEventsArray.push({
                        EventTypeName: 'EVENTS',
                        EventList: data.Data.filter(function (obj) {
                            return obj.EventTypeLookUpName !== 'program' && obj.EventTypeLookUpName !== 'other';
                        })
                    });
                    $scope._ListOfEventsArray.push({
                        EventTypeName: 'PROGRAMS',
                        EventList: data.Data.filter(function (obj) {
                            return obj.EventTypeLookUpName === 'program';
                        })
                    });
                    var otherText = '';
                    $scope._ListOfEventsArray.push({
                        EventTypeName: 'OTHERS',
                        EventList: data.Data.filter(function (obj) {
                            return obj.EventTypeLookUpName === 'other';
                        })
                    });
                }
                else {
                    $scope._ListOfEventsArray.push({ EventTypeName: 'EVENTS', EventList: [] });
                    $scope._ListOfEventsArray.push({ EventTypeName: 'PROGRAMS', EventList: [] });
                    $scope._ListOfEventsArray.push({ EventTypeName: 'OTHERS', EventList: [] });
                }
            });
        };
        $scope.OpenSignUPDialog = function (eventMetaId) {
            var detailParams = {
                EventMetaId: eventMetaId,
                UserTimezone: global.userTimezoneOffset,
                OverrideByEventTimeZone: true
            };
            token = localStorage._Token;
            API.getWithParams('/Scheduler/GetEventDetailById', detailParams).then(function (dataResult) {
                $scope._eventDetail = dataResult;

                $scope._eventDetail.availableSeats = dataResult.MaxMemberAllowed - dataResult.SignupCount;

                var sDate = moment($scope._eventDetail.StartDate.toString()).format('MM/DD/YYYY');
                var eDate = moment($scope._eventDetail.EndDate.toString()).format('MM/DD/YYYY');

                if (sDate == eDate) {
                    $scope._eventDetail.EventDate = $scope._eventDetail.StartDate;
                } else {
                    $scope._eventDetail.EventDate = '';
                }

                $("#radOnlyEvent").modal('show');
            });
        };
        $scope.gotoEventPublicURL = function (Guid, EventMetaId) {
            var url = baseURL + '/Web/JoinEvent?confirm=&guid=' + Guid + '&iid=' + EventMetaId;
            var win = window.open(url);
            win.focus();
        };
        $scope.signUpEventFromHere = function (eventMetaId, eventTitle, isSignUpRequired) {

            if (localStorage._UserType == 'Coach') {

                $("#radOnlyEvent").modal('hide');

                setTimeout(function () {
                    window.location = baseURL + "/admin-c#/event?eid=" + eventMetaId;
                }, 500)
            }
            if (localStorage._UserType == 'Player') {
                $("#radOnlyEvent").modal('hide');

                setTimeout(function () {
                    window.location = baseURL + "/user-p#/event?eid=" + eventMetaId;
                }, 500)
            }

        };

        $scope.loginCheckForEventSignUp = function (eventMetaId, eventTitle, isSignUpRequired, openEventPopup, item, buttonClick) {

            if (localStorage['_Token']) {
                $.get(apiURL + '/Values/GetCurrentDate').success(function (data) {
                    if (moment(data) < moment(localStorage._TokenExpires)) {
                        $scope.isUserLoggedIn = true;
                        if (openEventPopup) {
                            $scope.OpenSignUPDialog(eventMetaId);

                        }
                        else {
                            $scope.signUpEventFromHere(eventMetaId, eventTitle, isSignUpRequired);

                        }
                    }
                    else if (global.requestRefreshToken) {
                        global.requestRefreshToken = false;
                        var params = 'grant_type=refresh_token&client_id=&refresh_token=' + localStorage['_RefreshToken'];
                        $.post(tokenURL, params)
                        .success(function (data) {
                            localStorage._Token = data['access_token'];
                            localStorage._RefreshToken = data['refresh_token'];
                            localStorage._TokenExpiresIn = data['expires_in'];
                            localStorage._TokenIssued = data['.issued'];
                            localStorage._TokenExpires = data['.expires'];
                            $scope.isUserLoggedIn = true;
                            if (openEventPopup) {
                                $scope.OpenSignUPDialog(eventMetaId);
                            }
                            else {

                                $scope.signUpEventFromHere(eventMetaId, eventTitle, isSignUpRequired);
                            }
                        })
                        .error(function (data) {
                            global.clearLocalStorage();
                            $scope.isUserLoggedIn = false;
                            $scope.OpenSignUPDialog(eventMetaId);
                        });
                    }
                });
            }
            else {
                global.clearLocalStorage();
                $scope.isUserLoggedIn = false;
                $scope.OpenSignUPDialog(eventMetaId);
            }



            if (buttonClick == "SignUp") {
                $scope.organizationProfileSliderCloseBtn();
            }
           
            if (buttonClick == "afterMore") {              
                $scope.organizationProfileSliderCloseBtn();
            }


        }

        $scope.goToWebSite = function () {
            if ($scope._orgInfo.Website && $scope._orgInfo.Website != null && $scope._orgInfo.Website != '') {
                window.open($scope._orgInfo.Website, '_blank');
            }
        };
        $scope.gotoLoginToSignUpForEvent = function (eventMetaId) {
            localStorage._JoinToEventMetaId = eventMetaId;
            localStorage._OrgLogoPublic = $scope.orgLogo;
            //window.open(baseURL + "/account/#/login", "_blank");
            window.open(baseURL + '/account/#/login?jorgId=' + $scope._orgInfo.OrganizationId, '_blank');

        }
        $scope.gotoRegisterToSignUpForEvent = function (eventMetaId) {
            localStorage._JoinToEventMetaId = eventMetaId;
            localStorage._OrgLogoPublic = $scope.orgLogo;
            //window.open(baseURL + "/account/#/register", "_blank");
            window.open(baseURL + '/account/#/register?jorgId=' + $scope._orgInfo.OrganizationId, '_blank');

        }
        $scope.JoinInOrganization = function () {
            localStorage._OrgBrandImg = $scope.orgBrandImage;
            localStorage._OrgLogoPublic = $scope.orgLogo;
            window.open(baseURL + '/account/#/register?jorgId=' + $scope._orgInfo.OrganizationId, '_blank');
        };
        $scope.goToLoginPage = function () {
            localStorage._OrgBrandImg = $scope.orgBrandImage;
            localStorage._OrgLogoPublic = $scope.orgLogo;
            window.open(baseURL + '/account/#/login?jorgId=' + $scope._orgInfo.OrganizationId, '_blank');
        };

        $rootScope.getOrgPublicProfile = function (orgId) {
            loadOrgInformations(orgId);

            setTimeout(function () {
                global.slideModalShow('#organizationProfileSlider', '.page-header', 'F');
            }, 500);
        };

        $scope.organizationProfileSliderCloseBtn = function () {
            global.slideModalShow('#organizationProfileSlider', '.page-header', 'F');
        };



    }]);

})(angular.module('OrgPublicProfileModule', []));