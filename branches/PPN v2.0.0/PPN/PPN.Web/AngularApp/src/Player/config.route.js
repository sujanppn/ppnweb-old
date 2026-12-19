
(function (app) {
    'use strict';

    app.config(['$routeProvider', 'PPN_APP_VERSION', function ($routeProvider, PPN_APP_VERSION) {

        var rV = '?V=' + PPN_APP_VERSION.FileVersion;

        $routeProvider.
            when('/playerhome/', {
                templateUrl: baseURL + '/AngularApp/src/Player/views/homePlayerPerformance.html' + rV,
                controller: 'PlayerPerformanceCenterCtrl'
            }).
            when('/playerprofile/', {
                templateUrl: baseURL + '/AngularApp/src/Player/views/playerProfileIndex.html' + rV
            }).
            //when('/playerprofile/', {
            //    templateUrl: baseURL + '/AngularApp/src/Player/views/Dev1.html'
            //}).
            when('/setting/', {
                templateUrl: baseURL + '/AngularApp/src/Player/views/setting.html' + rV
            }).
            when('/allnotificationplayer/', {
                templateUrl: baseURL + '/AngularApp/src/Player/views/showAllNotificationPlayer.html' + rV
            }).
            when('/messageplayer/', {
                templateUrl: baseURL + '/AngularApp/src/Player/views/messagePlayer.html' + rV
            }).
            when('/playermyteam/', {
                templateUrl: baseURL + '/AngularApp/src/Player/views/playerMyTeam.html' + rV,
                controller: 'MyTeamPlayerCtrl',
                resolve: {
                    myTeamListService: ['playerLookupService', function (playerLookupService) {
                        return playerLookupService.getMyTeamList();
                    }]
                }
            }).
            when('/basicInfo/', {
                templateUrl: baseURL + '/AngularApp/src/Player/views/basicInfo.html' + rV
            }).
            when('/event/', {
                templateUrl: baseURL + '/AngularApp/src/Player/views/eventInformation.html' + rV,
                controller: ''
            }).
            when('/playercalendar/', {
                templateUrl: baseURL + '/AngularApp/src/Player/views/playerCalendar.html?' + rV,
                controller: ''
            }).
            when('/dev1', {
                templateUrl: baseURL + '/AngularApp/src/Player/views/Dev1.html' + rV
            }).
            when('/dev2', {
                templateUrl: baseURL + '/AngularApp/src/Player/views/Dev2.html' + rV
            }).
            when('/chat', {
                templateUrl: baseURL + '/AngularApp/src/CommonUser/views/Chat/chatApp.html' + rV
            }).
            when('/eventUnSubscribe/', {
                templateUrl: baseURL + '/AngularApp/src/CommonUser/views/eventUnSubscribe.html' + rV,
                controller: 'EventUnSubscribeCtrl'
            }).
            when('/profile/', {
                templateUrl: baseURL + '/AngularApp/src/CommonUser/views/profile.html' + rV,
                controller: 'PublicProfileCenterCtrl'
            }).
            when('/programbuilder/', {
                templateUrl: baseURL + '/AngularApp/src/CommonUser/views/programbuilder.html' + rV,
                controller: 'ProgramBuilderCtrl',
                resolve: resolver(true)
            }).
            when('/bioMeasurement/', {
                templateUrl: baseURL + '/AngularApp/src/Player/views/playerBioMeasurement.html' + rV
            }).
            when('/playerGoals/', {
                templateUrl: baseURL + '/AngularApp/src/Player/views/playerGoals.html' + rV
            }).
            when('/kpm/', {
                templateUrl: baseURL + '/AngularApp/src/Player/views/kpm.html' + rV,
                controller: 'KPMCtrl'
            }).
            when('/nutrition/', {
                templateUrl: baseURL + '/AngularApp/src/CommonUser/views/nutrition.html' + rV
            }).
            when('/activityreport/', {
                templateUrl: baseURL + '/AngularApp/src/Player/views/activityReport.html' + rV,
                controller: 'ActivityReportCtrl'
            }).
            when('/playerunsubscribe', {
                templateUrl: baseURL + '/AngularApp/src/Player/views/playerUnsubscribe.html' + rV
            }).
            when('/working', {
                templateUrl: baseURL + '/AngularApp/src/CommonUser/views/working.html' + rV
            }).
            when('/programs/', {
                templateUrl: baseURL + '/AngularApp/src/CommonUser/views/programListPage.html' + rV,
                controller: 'ProgramListCtrl',
                resolve: resolver(true)
            }).
            when('/playercontracts', {
                templateUrl: baseURL + '/AngularApp/src/CommonUser/views/userOwnContract.html' + rV,
                controller: 'UserOwnContractCtrl'
            }).
            when('/survey', {
                templateUrl: baseURL + '/AngularApp/src/CommonUser/views/SurveyForm.html' + rV
            }).
            when('/license', {
                templateUrl: baseURL + '/AngularApp/src/Player/views/License/PlayerLicense.html' + rV
            }).

            when('/billing', {
                templateUrl: baseURL + '/AngularApp/src/Player/views/License/PlayerBilling.html' + rV
            }).
            when('/search', {
                templateUrl: baseURL + '/AngularApp/src/CommonUser/views/search.html' + rV
            }).
            when('/orgmembership', {
                templateUrl: baseURL + '/AngularApp/src/Player/views/OrgMembership/playerMembershipPlan.html' + rV
            }).

            when('/orgplayermembership', {
                templateUrl: baseURL + '/AngularApp/src/Player/views/OrgMembership/playerMembershipPlan.html' + rV
            }).
            when('/playerMembershipPayments', {
                templateUrl: baseURL + '/AngularApp/src/Player/views/OrgMembership/playerMembershipPayments.html' + rV
            }).
             when('/playerActivityLog', {
                 templateUrl: baseURL + '/AngularApp/src/Player/views/playerActivityLog.html' + rV
             }).
            when('/activitylogentry', {
                templateUrl: baseURL + '/AngularApp/src/Player/views/ActivityLogEntry/ActivityLogEntry.html' + rV
            }).
            when('/playerActivityLogPrint', {
                templateUrl: baseURL + '/AngularApp/src/CommonUser/views/playerActivityLogPrint.html' + rV
            }).
            when('/help', {
                templateUrl: baseURL + '/AngularApp/src/CommonUser/views/HelpDoc/HelpPage.html' + rV
            }).
             when('/playerlicenseadd', {
                 templateUrl: baseURL + '/AngularApp/src/Player/views/License/PlayerLicenseAdd.html' + rV
             }).
            when('/playerlicenseall', {
                templateUrl: baseURL + '/AngularApp/src/Player/views/License/PlayerLicenseAll.html' + rV
            }).
            when('/eventreportofplayer', {
                templateUrl: baseURL + '/AngularApp/src/Player/views/Reports/eventReportOfPlayer.html' + rV
            }).
            when('/playerparentmap', {
                templateUrl: baseURL + '/AngularApp/src/Player/Parent/views/playerParentMap.html' + rV,
                controller: 'PlayerParentMapCtrl',
                resolve: resolverForParent(true)
            }).
            when('/myparents', {
                templateUrl: baseURL + '/AngularApp/src/Player/views/myparents.html' + rV,
                controller: 'MyPatentsCtrl'
            }).
            when('/parentland', {
                templateUrl: baseURL + '/AngularApp/src/Player/Parent/views/parentland.html' + rV,
                controller: 'ParentLandPageCtrl'
			}).
			when('/reportPlayerHH', {
				templateUrl: baseURL + '/AngularApp/src/CommonUser/views/HitterHandicap/HHReport.html' + rV,
				controller: 'HHReportCtrl'
			}).

			when('/HHperplayerprint', {
				templateUrl: baseURL + '/AngularApp/src/CommonUser/views/HitterHandicap/HHPerPlayerPrint.html' + rV,
				controller: 'HitterHandicapCtrl'
			}).

            when('/evalreport/', {
                templateUrl: baseURL + '/AngularApp/src/Player/views/Reports/evaluationListReportPlayer.html' + rV
            }).
            when('/evalreportPrint', {
                templateUrl: baseURL + '/AngularApp/src/Player/views/Reports/evaluationDetailReportPlayerPrint.html' + rV,
                controller:'EvaluationDetailReportPlayerCtrl'
            }).
            when('/orgprofile', {
                templateUrl: baseURL + '/AngularApp/src/Player/views/OrgProfile/organizationProfile.html' + rV
            }).
            when('/partners', {
                templateUrl: baseURL + '/AngularApp/src/CommonUser/views/partners.html' + rV,
                controller: 'PartnerCtrl'
            }).
            when('/leaguestandings', {
                templateUrl: baseURL + '/AngularApp/src/Player/views/LeagueModulePlayer/PlayerLeagueStandings.html' + rV,
            }).
            when('/playoffs', {
                templateUrl: baseURL + '/AngularApp/src/Player/views/LeagueModulePlayer/PlayerLeaguePlayoffs.html' + rV,
            }).

            otherwise({
                redirectTo: '/playerhome'
            });
    }]);

    app.config(['$httpProvider', function ($httpProvider) {
        $httpProvider.interceptors.push(['$q', function ($q) {
            return {
                responseError: function (rejection) {
                    if (rejection.status <= 0) {
                        console.log("Web API refused to connect !! Please make sure that your Web API is up and running..");
                    }
                    return $q.reject(rejection);
                }
                // response: function (response) {
                //console.log(response);
                // if (response.status === 200) {
                // setTimeout(function () {
                // global.changeCoachPlayerIntoTeacherStudent();
                // }, 2000);
                // }
                // return response;
                // }
            };
        }]);
    }]);

    var resolver = function (value) {
        return {
            load: ['$q', '$location', function ($q, $location) {

                var deferred = $q.defer();
                if (localStorage['_OrgId'] && localStorage['_OrgId'] !== '0') {
                    deferred.resolve();
                } else {
                    if (localStorage._UserType === 'Coach') {
                        deferred.reject();
                        $location.url('/redirect');
                    } else {
                        deferred.resolve();
                    }
                }
                return deferred.promise;
            }]
        }
    }

    var resolverForParent = function () {
        return {
            load: ['$q', '$location', function ($q, $location) {
                var deferred = $q.defer();
                if (localStorage._UserType === 'Parent') {
                    deferred.resolve();
                } else {
                    deferred.reject();
                    $location.url('/redirect');
                }
                return deferred.promise;
            }]
        }
    };

    app.factory('playerLookupService', ['$http', function ($http) {
        var sdo = {
            getMyTeamList: function () {
                var sportsId = localStorage._SelectedSportsId;

                var url = "";
                url = apiURL + "/Profile/GetMyTeams/" + sportsId;
                if (localStorage._UserType === "Parent") {
                    url = apiURL + "/Profile/GetMyTeams/" + sportsId + "/" + localStorage._SelectedChlidUserId;
                }


                var promise = $http({
                    method: 'GET',
                    url: url,
                });
                promise.success(function (data, status, headers, conf) {
                    return data;
                });
                return promise;
            }
        };
        return sdo;
    }]);

    app.controller('DuePaymentNotificationCtrl', ['$scope', 'API', '$http', '$rootScope', '$timeout', '$location', function ($scope, API, $http, $rootScope, $timeout, $location) {
        $scope._pendingPaymetList = [];
        $scope._totalPadingAmount = 0;

        var getOrgMembershipBillPlayer = function () {
            $scope._totalPadingAmount = 0;
            var requestModel = {};
            requestModel.BillState = 'pending';
            requestModel.ShowAll = 1;
            API.getWithParams("/OrgMembership/OrgMembershipBillPlayer", requestModel, { ShowLoader: true }).then(function (data) {
                $scope._pendingPaymetList = [];
                angular.copy(data.Data.OrgMembershipBill, $scope._pendingPaymetList);
                if ($scope._pendingPaymetList.length > 0) {
                    for (var i = 0; i < $scope._pendingPaymetList.length; i++) {
                        $scope._totalPadingAmount += $scope._pendingPaymetList[i].BillTotalAmt;
                    }
                }
            });
        }; getOrgMembershipBillPlayer();

        $rootScope.reCallDuePaymentNotification = function () {
            $scope._totalPadingAmount = 0;
            var requestModel = {};
            requestModel.BillState = 'pending';
            requestModel.ShowAll = 1;
            API.getWithParams("/OrgMembership/OrgMembershipBillPlayer", requestModel, { ShowLoader: true }).then(function (data) {
                $scope._pendingPaymetList = [];
                angular.copy(data.Data.OrgMembershipBill, $scope._pendingPaymetList);
                if ($scope._pendingPaymetList.length > 0) {
                    for (var i = 0; i < $scope._pendingPaymetList.length; i++) {
                        $scope._totalPadingAmount += $scope._pendingPaymetList[i].BillTotalAmt;
                    }
                }
                if ($scope._totalPadingAmount > 0) {
                    $('.ppn-float-notification').show(500);
                } else {
                    $('.ppn-float-notification').hide(500);
                }
            });
        };
        $scope.goToPlayerMembershipPayments = function (item) {
            location.assign(baseURL + "/user-p#/playerMembershipPayments");
        };
    }]);

})(angular.module('PlayerModuleSPA'));