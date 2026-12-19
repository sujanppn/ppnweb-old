
(function () {
    var app = angular.module('OrganizationProfileApp', [
        'blockUI',
        'CommonModule',
        'inform',
        'showdown',
        'datePicker'
    ]);
    var uniqueItems = function (data, key) {
        var result = [];
        for (var i = 0; i < data.length; i++) {
            var value = data[i][key];
            if (result.indexOf(value) == -1) {
                result.push(value);
            }
        }
        return result;
    };
    app.filter('groupBy',
        function () {
            return function (collection, key) {
                if (collection === null) return;
                return uniqueItems(collection, key);
            };
        });
    var baseUrl = $('base').first().attr("href");
    app.constant('baseUrl', baseUrl);
    app.run(['$http', '$rootScope', function ($http, $rootScope) {
        $http.defaults.headers.common.Authorization = 'Bearer ' + localStorage._Token;
    }]);
    $('#footer').hide();
    var path = window.location.pathname;
    var orgName = path.substring(path.lastIndexOf("/") + 1, path.length);

    app.controller('OrganizationProfileCtrl', ['$scope', 'API', '$location', '$timeout', 'inform',
        function ($scope, API, $location, $timeout, inform) {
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
            $scope.eventName = '';

            $scope.dateformat = "MM/dd/yyyy";
            $scope.dates = {
                startDate: new moment().format('MM/DD/YYYY'),
                endDate: new moment().add(6, 'months').format('MM/DD/YYYY')
            };

            $scope.programTypeCode = '';
            $scope.eventTypeList = [];
            $scope.programTypeList = [];

            $scope.isEventSearchEmpty = false;

            //var getEventTypes = function () {
            //    API.get("/EventType/GetEventTypes").then(function (result) {
            //        alert(JSON.stringify(result));
            //    });
            //}; getEventTypes();

            var getProgramTypeList = function () {
                //API.get("/Scheduler/GetProgramTypeLookUp").then(function (data) {
                //    $scope.programTypeList = data;
                //}, function (data) {
                //    e.error([]);
                //});

                $scope.programTypeList = [
                    {
                        "ProgramTypeId": 7,
                        "EventTypeId": 5,
                        "ProgramTypeCode": "BENCHMARK",
                        "ProgramTypeName": "BenchMark",
                        "IsEvaluationRequired": true
                    }, {
                        "ProgramTypeId": 12,
                        "EventTypeId": 5,
                        "ProgramTypeCode": "CAMP",
                        "ProgramTypeName": "Camp",
                        "IsEvaluationRequired": true
                    }, {
                        "ProgramTypeId": 4,
                        "EventTypeId": 5,
                        "ProgramTypeCode": "EVALUATION",
                        "ProgramTypeName": "Evaluation",
                        "IsEvaluationRequired": true
                    }, {
                        "ProgramTypeId": 10,
                        "EventTypeId": 5,
                        "ProgramTypeCode": "PRACTICE",
                        "ProgramTypeName": "Practice",
                        "IsEvaluationRequired": true
                    }, {
                        "ProgramTypeId": 5,
                        "EventTypeId": 5,
                        "ProgramTypeCode": "TEST",
                        "ProgramTypeName": "Test",
                        "IsEvaluationRequired": true
                    }, {
                        "ProgramTypeId": 8,
                        "EventTypeId": 5,
                        "ProgramTypeCode": "TRAINING",
                        "ProgramTypeName": "Training Plan",
                        "IsEvaluationRequired": true
                    }, {
                        "ProgramTypeId": 1,
                        "EventTypeId": 5,
                        "ProgramTypeCode": "TRYOUT",
                        "ProgramTypeName": "Tryout",
                        "IsEvaluationRequired": true
                    }, {
                        "ProgramTypeId": 11,
                        "EventTypeId": 5,
                        "ProgramTypeCode": "WORKOUT",
                        "ProgramTypeName": "Workout",
                        "IsEvaluationRequired": true
                    }
                ];

            }; getProgramTypeList();

            $scope.locationList = [];
            $scope.filterLocationId = "";
            var getLocationList = function () {
                $scope.locationList = [];
                if (!$scope._orgInfo.OrganizationId || $scope._orgInfo.OrganizationId === '0') {
                    console.log('No Org');
                    return;
                }
                API.get("/Location/GetLocations/" + $scope._orgInfo.OrganizationId + '/true').then(function (data) {
                    if (data.Data) {
                        $scope.locationList = data.Data;
                    }
                });
            }

            function convertTextLinkToHtmlLinks(text) {
                var exp = /(\b(https?|ftp|file):\/\/[-A-Z0-9+&@#\/%?=~_|!:,.;]*[-A-Z0-9+&@#\/%=~_|])/ig;
                var text1 = text.replace(exp, "<a href='$1' target='_blank'>$1</a>");
                var exp2 = /(^|[^\/])(www\.[\S]+(\b|$))/gim;
                return text1.replace(exp2, '$1<a target="_blank" href="http://$2">$2</a>');
            }

            var loadOrgInformations = function () {
                API.get('/OrgPublic/GetInfo/' + orgName, { ShowLoader: true }).then(function (data) {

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

                    //get station list
                    getPublicStationList();

                    getLocationList();

                }, function (data) {
                    $scope._orgInfo.ProfilePhoto = '';
                    $scope.orgLogo = dummyOrgLogoURL;
                    setTimeout(function () {
                        location.assign(baseURL);
                    }, 2000);
                });
            };
            loadOrgInformations();
            var EventTypeArrayModel = [
                {
                    EventTypeName: '',
                    EventList: []
                },
                {
                    EventTypeName: '',
                    EventList: []
                }
            ];
            var getEventsList = function () {

                $scope.isEventSearchEmpty = false;
                var sDate, eDate;
                if ($scope.dates.startDate && $scope.dates.endDate) {
                    sDate = moment($scope.dates.startDate.toString()).format('MM/DD/YYYY');
                    eDate = moment($scope.dates.endDate.toString()).format('MM/DD/YYYY');
                } else {
                    sDate = new moment().format('MM/DD/YYYY');
                    eDate = new moment().format('MM/DD/YYYY');
                }

                if ($scope.eventName && $scope.eventName != '') {
                    sDate = new moment().format('MM/DD/YYYY');
                    eDate = new moment().add(24, 'months').format('MM/DD/YYYY');
                    $scope.programTypeCode = '';
                }

                var detailParams = {
                    OrgId: '',
                    PPNDomain: orgName,
                    filterByTitle: ($scope.eventName && $scope.eventName != '') ? $scope.eventName : "",
                    filterByStartDate: sDate,
                    filterByEndDate: eDate,
                    userTimezone: global.userTimezoneOffset,
                    filterByEvaluation: '',
                    programType: ($scope.programTypeCode && $scope.programTypeCode != '') ? $scope.programTypeCode : '',
                    LocationId: $scope.filterLocationId > 0 ? $scope.filterLocationId : null
                };

                if ($scope._orgInfo.OrganizationId && $scope._orgInfo.OrganizationId != 0 && $scope._orgInfo.OrganizationId != '0' && $scope._orgInfo.OrganizationId != null && $scope._orgInfo.OrganizationId != '') {
                    detailParams.OrgId = $scope._orgInfo.OrganizationId;
                }

                $scope._ListOfEventsArray = [];

                var config = { ShowLoader: false };

                $('#eventPleaseWait').addClass('loader');

                API.getWithParams('/OrgPublic/GetEventList', detailParams, config).then(function (data) {

                    $('#eventPleaseWait').removeClass('loader');
                    if (data.Data && data.Data.length) {
                        $scope._ListOfEventsArray.push({
                            EventTypeName: 'EVENTS',
                            EventList: data.Data.filter(function (obj) {
                                return obj.EventTypeLookUpName !== 'program' && obj.EventTypeLookUpName !== 'products' && obj.EventTypeLookUpName !== 'services';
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
                            EventTypeName: 'SERVICES',
                            EventList: data.Data.filter(function (obj) {
                                return obj.EventTypeLookUpName === 'services';
                            })
                        });

                        $scope._ListOfEventsArray.push({
                            EventTypeName: 'PRODUCTS',
                            EventList: data.Data.filter(function (obj) {
                                return obj.EventTypeLookUpName === 'products';
                            })
                        });

                        $scope.isEventSearchEmpty = false;
                    }
                    else {
                        $scope._ListOfEventsArray.push({ EventTypeName: 'EVENTS', EventList: [] });
                        $scope._ListOfEventsArray.push({ EventTypeName: 'PROGRAMS', EventList: [] });
                        $scope._ListOfEventsArray.push({ EventTypeName: 'SERVICES', EventList: [] });
                        $scope._ListOfEventsArray.push({ EventTypeName: 'PRODUCTS', EventList: [] });


                        $scope.isEventSearchEmpty = true;
                    }

                    //setTimeout(function () {
                    //    $('.isotop-grid').isotope({
                    //        itemSelector: '.iso-grid-items',
                    //        percentPosition: true,
                    //        masonry: {
                    //            columnWidth: '.grid-sizer'
                    //        }
                    //    });
                    //}, 1000);

                });
            };

            $scope.searchEvents = function () {
                //$scope._ListOfEventsArray.length = 1;
                getEventsList();
                $scope._ListOfEventsArray.length = 1;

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

                    if ($scope._eventDetail.TournamentUrl.indexOf("http") < 0) {
                        $scope._eventDetail.TournamentUrl = "http://" + $scope._eventDetail.TournamentUrl;
                    }

                    $scope._eventDetail.availableSeats = dataResult.MaxMemberAllowed - dataResult.SignupCount;

                    var sDate = moment($scope._eventDetail.StartDateWithTimeZone.toString()).format('MM/DD/YYYY');
                    var eDate = moment($scope._eventDetail.EndDateWithTimeZone.toString()).format('MM/DD/YYYY');

                    if (sDate === eDate) {
                        $scope._eventDetail.EventDate = $scope._eventDetail.StartDateWithTimeZone;
                    } else {
                        $scope._eventDetail.EventDate = '';
                    }

                    $scope._eventDetail.Description = convertTextLinkToHtmlLinks($scope._eventDetail.Description);

                    $timeout(function () {
                        $(".description-wrapper pre").html($scope._eventDetail.Description);
                    }, 300);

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

                    window.location = baseURL + "/admin-c#/event?eid=" + eventMetaId;
                }
                if (localStorage._UserType == 'Player') {

                    window.location = baseURL + "/user-p#/event?eid=" + eventMetaId;

                }

            };

            $scope.loginCheckForEventSignUp = function (eventMetaId, eventTitle, isSignUpRequired, openEventPopup, item) {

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
                $timeout(function () {
                    $(".textToLinkRpl").each(function () {
                        $(this).html($(this).html().replace(/((http|https|ftp):\/\/[\w?=&.\/-;#~%-]+(?![\w\s?&.\/;#~%"=-]*>))/g, '<a href="$1" target="_blank">$1</a> '));
                    });
                }, 1000);
            }

            $scope.goToWebSite = function () {
                if ($scope._orgInfo.Website && $scope._orgInfo.Website != null && $scope._orgInfo.Website != '') {

                    if ($scope._orgInfo.Website.indexOf('http') == -1) {
                        window.open('http://' + $scope._orgInfo.Website, '_blank');
                    } else {

                        window.open($scope._orgInfo.Website, '_blank');
                    }
                }
            };

            $scope.gotoLoginToSignUpForEvent = function (eventMetaId) {
                localStorage._JoinToEventMetaId = eventMetaId;
                localStorage._OrgLogoPublic = $scope.orgLogo;
                //window.open(baseURL + "/account/#/login", "_blank");
                window.open(baseURL + '/account/#/login?jorgId=' + $scope._orgInfo.OrganizationId + '&' + 'jeventMetaId=' + eventMetaId, '_blank');
            }
            $scope.gotoRegisterToSignUpForEvent = function (eventMetaId) {
                localStorage._JoinToEventMetaId = eventMetaId;
                localStorage._OrgLogoPublic = $scope.orgLogo;
                //window.open(baseURL + "/account/#/register", "_blank");
                window.open(baseURL + '/account/#/register?jorgId=' + $scope._orgInfo.OrganizationId + '&' + 'jeventMetaId=' + eventMetaId, '_blank');

            }
            $scope.JoinInOrganization = function () {
                localStorage._OrgBrandImg = $scope.orgBrandImage;
                localStorage._OrgLogoPublic = $scope.orgLogo;
                window.open(baseURL + '/account/#/register?jorgId=' + $scope._orgInfo.OrganizationId, '_blank');
            };
            $scope.goToLoginPage = function () {
                localStorage._OrgBrandImg = $scope.orgBrandImage;
                localStorage._OrgLogoPublic = $scope.orgLogo;
                localStorage.removeItem('_JoinToEventMetaId');
                window.open(baseURL + '/account/#/loginorg?jorgId=' + $scope._orgInfo.OrganizationId, '_blank');

                // window.open(baseURL + '/account/#/loginorg?jorgId=' + $scope._orgInfo.OrganizationId, '_blank');

            };

            $scope.goToLeagueStandingPage = function (orgCode) {

                window.open(baseURL + '/Web/LeagueStandings' + '/' + orgCode);
            };

            $scope.viewEventDoc = function (docURL) {
                window.open(docURL, "_blank");
            };

            //Stations
            $scope._publiStationList = [];
            $scope.searchStationName = "";
            $scope._enableGotoReservationBtn = true;

            var getPublicStationList = function () {
                var params = {
                    Page: 1,
                    PageSize: 50,
                    OrganizationId: $scope._orgInfo.OrganizationId,
                    Field: "",
                    Dir: "",
                    LocationId: 0,
                    SearchText: "",
                    ShowllAll: true,
                    IsPublic: true
                };

                API.getWithParams("/Station/GetStationList", params).then(function (data) {
                    if (data.Data) {
                        $scope._publiStationList = data.Data.Stations;
                    }
                });
            }

            var loginCheckForReservation = function () {
                if (localStorage['_Token']) {
                    $.get(apiURL + '/Values/GetCurrentDate').success(function (data) {
                        if (moment(data) < moment(localStorage._TokenExpires)) {
                            $scope.isUserLoggedIn = true;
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
                                })
                                .error(function (data) {
                                    global.clearLocalStorage();
                                    $scope.isUserLoggedIn = false;
                                });
                        }
                    });
                }
                else {
                    global.clearLocalStorage();
                    $scope.isUserLoggedIn = false;
                }
                $timeout(function () {
                    $(".textToLinkRpl").each(function () {
                        $(this).html($(this).html().replace(/((http|https|ftp):\/\/[\w?=&.\/-;#~%-]+(?![\w\s?&.\/;#~%"=-]*>))/g, '<a href="$1" target="_blank">$1</a> '));
                    });
                }, 1000);
            }

            $scope._station = {};
            $scope.showStationDetail = function (stationId) {
                API.get("/Station/GetStationDetail?stationId=" + stationId).then(function (data) {
                    $scope._station = data.Data;
                    $scope._enableGotoReservationBtn = true;
                    $("#publicStationViewSlider").modal('show');
                });
                loginCheckForReservation();
            }

            $scope.gotoLoginForReservation = function (station) {
                var psId = station.StationId, psOrgId = station.OrganizationId, psLocId = station.LocationId;
                window.open(baseURL + '/account/#/login?psOrgId=' + psOrgId + '&psLocId=' + psLocId + '&psId=' + psId, '_self');
            }
            $scope.gotoRegisterForReservation = function (station) {
                var psId = station.StationId, psOrgId = station.OrganizationId, psLocId = station.LocationId;
                window.open(baseURL + '/account/#/register?psOrgId=' + psOrgId + '&psLocId=' + psLocId + '&psId=' + psId, '_self');
            }
            $scope.gotoReservationCalendar = function (station) {
                if (localStorage["_UserType"] === "Coach") {
                    var psId = station.StationId, psOrgId = station.OrganizationId, psLocId = station.LocationId;

                    var roleList = JSON.parse(localStorage['_Roles'])['ROLELIST'];
                    var org = global.getMatchedPropertyByProperty(roleList, 'OrganizationId', psOrgId, null);

                    if (org) {
                        window.open(baseURL + '/admin-c#/reservation?psOrgId=' + psOrgId + '&psLocId=' + psLocId + '&psId=' + psId, '_self');
                    }
                    else {
                        //alert("You are not a member of this organization. Please contact organization administrator for further details. Thank you.");
                        window.location = baseURL + '/admin-c#/errorReservation';
                        return;

                        /*
                        var params = {
                            StationId: psId
                        };
                        $scope._enableGotoReservationBtn = false;
                        API.post("/Reservation/ReservePublicStation", JSON.stringify(params)).then(function (res) {
                            if (res.Data && res.Data.length) {
                                var roleJson = JSON.parse(res.Data)["ROLELIST"][0];
                                roleList.push(roleJson);

                                var newRoles = {};
                                var roles = JSON.parse(localStorage['_Roles']);
                                for (var k in roles) {
                                    newRoles[k] = (k === 'ROLELIST') ? roleList : roles[k];
                                };
                                localStorage['_Roles'] = JSON.stringify(newRoles);

                                setTimeout(function () {
                                    window.open(baseURL + '/admin-c#/reservation?psOrgId=' + psOrgId + '&psLocId=' + psLocId + '&psId=' + psId, '_self');
                                }, 199);
                                
                            }
                        }, function (res) {
                            alert('Sorry! an error occurred. Please try again later.');
                            $scope._enableGotoReservationBtn = true;
                        });
                        */
                    }
                }
                else {
                    alert("Rental facility is only available for coach at the moment. Thank you!");
                }
            }

            $scope.windowSize = $(window).width();
            $(window).resize(function () {
                $scope.$apply(function () {
                    $scope.windowSize = $(window).width();
                });

            });


        }]);

})();

angular.element(document).ready(function () {

    setTimeout(function () {
        $('.loader').remove();
        $('#tryoutContent').show();
    }, 1000)

});

$(window).load(function () {
    $("meta[name='description']").attr("content", "Organization Profile");
});
