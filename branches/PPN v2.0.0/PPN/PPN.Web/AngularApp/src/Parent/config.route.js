
(function (app) {
    'use strict';

    app.config(['$routeProvider', 'PPN_APP_VERSION', function ($routeProvider, PPN_APP_VERSION) {

        var rV = '?V=' + PPN_APP_VERSION.FileVersion;

        $routeProvider.
            when('/parenthome', {
                templateUrl: baseURL + '/AngularApp/src/Parent/views/homeParentPerformance.html' + rV,
            }).
            when('/parentcalendar/', {
                templateUrl: baseURL + '/AngularApp/src/Parent/views/parentCalendar.html' + rV,
            }).
            otherwise({
                redirectTo: '/parenthome'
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

    app.factory('playerLookupService', ['$http', function ($http) {
        var sdo = {
            getMyTeamList: function () {
                var sportsId = localStorage._SelectedSportsId;
                var promise = $http({
                    method: 'GET',
                    url: apiURL + "/Profile/GetMyTeams/" + sportsId,
                });
                promise.success(function (data, status, headers, conf) {
                    return data;
                });
                return promise;
            }
        }
        return sdo;
    }]);
    app.controller('InvitationRequestCtrl', ['$scope', 'API', function ($scope, API) {

        // alert('InvitationRequestCtrl');
        var giud = '';
        var giudList = [];
        $scope._inviteReq = {
            invitationCount: 0,
            Invitationgiud: 0
        };

        var getPendingInvitationCount = function () {
            API.get("/Invitation/GetOrgInvitationCount").then(function (data) {
                if (data !== undefined && data !== null) {
                    $scope._inviteReq.invitationCount = data;
                }
            });
        }
        getPendingInvitationCount();

        var username = localStorage._Username;
        var hub = $.connection.invitationHub;
        $.connection.hub.url = apiBaseURL + "/signalr";
        $.connection.hub.start().done(function () {
            hub.server.subscribe(username);
        });

        hub.client.UpdateInvitationCount = function (count) {
            $scope._inviteReq.invitationCount = count
            $scope.$apply();
        }

        var GetInvitationRequestList = function () {
            API.get('/Invitation/GetOrgPendingInvitationsV2').then(function (data) {

                if (data && data['Data']) {
                    $scope.InviteRequestList = data['Data'];
                }
            });
        };

        GetInvitationRequestList();

        var getPlayerSportsInfo = function () {
            API.get('/Profile/GetPlayerSportsJson').then(function (data) {
                if (data && data.Data) {
                    try {
                        localStorage._PlayerSports = JSON.stringify(data.Data.SportsList);
                        global.setSportsStorage();
                        location.reload();
                    } catch (e) {
                        localStorage._PlayerSports = '';
                    }
                }
            });
        };

        $scope.getRequestList = function () {

            if ($scope._inviteReq.invitationCount !== 0) {
                GetInvitationRequestList();
            }
        };
        $scope.acceptRequest = function (giud) {
            API.get('/Join/ByInvite/' + giud).then(function (result) {
                getPendingInvitationCount();
                getPlayerSportsInfo();
            });
        };

        $scope.denyRequest = function (giud) {

            API.post('/Invitation/Reject', "'" + giud + "'", { ShowLoader: false }).then(function (data) {
                //GetInvitationRequestList();
            });
        };
        $scope.seeAllInvitationList = function () {
            var UserType = localStorage._UserType;
            if (UserType === "Coach") {
                location.assign(baseURL + '/CoachProfile/ShowAllInvitation');
            }
            else if (UserType === "Player") {
                location.assign(baseURL + '/PlayerProfile/ShowAllInvitation');
            }
        };

    }]);
    app.controller('LogoutCtrl', ['$scope', '$http', function ($scope, $http) {

        function logOut() {
            global.clearLocalStorage();
            if (location.pathname === 'Web/Home') {
                location.reload();
            }
            else {
                location.assign(baseURL + '/Web/Home');
            }
        }

        function sessionTimeout() {
            global.clearLocalStorage();

            if (location.pathname === '/account/' || location.pathname === 'Web/Home' || location.pathname === '/' || location.pathname === '') {
                location.reload();
            }
            else {
                alert('Your session have expired. Please login to continue..');
                location.assign(baseURL + '/account/#/login');
            }
        }

        $scope.logout = function () {
            logOut();
        }

        $scope.setSessionRole = function () {
            if (localStorage['_OrgId'] && localStorage['_OrgId'] !== '0') {
                var _currentOrg = global.getMatchedPropertyByProperty(JSON.parse(localStorage['_Roles'])['ROLELIST'], 'OrganizationId', parseInt(localStorage['_OrgId']), null);
                if (_currentOrg !== null) {

                    $.get(baseURL + '/User/SetOrgRole/' + _currentOrg['RoleName'])
                    .success(function (data) {
                        location.reload();
                    })
                    .error(function (data) {
                        logOut();
                    });
                }
                else {
                    sessionTimeout();
                }
            }
            else {
                logOut();
            }
        }

        $scope.isLoggedIn = function () {
            return (typeof localStorage._Token === "undefined" || localStorage._Token === null);
        }

        $scope.gotoProfile = function () {
            if (localStorage._UserType === 'Coach') {
                location.assign(baseURL + '/admin-c#/home');
            }
            else if (localStorage._UserType === 'Player') {
                location.assign(baseURL + '/user-p#/playerhome/');
            }
            else {
                global.clearLocalStorage();
                location.assign(baseURL);
            }
        }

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
   
})(angular.module('ParentModuleSPA'));