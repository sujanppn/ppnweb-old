
//Player
(function (module) {
    module.run(['$http', function ($http) {
        $http.defaults.headers.common.Authorization = 'Bearer ' + localStorage._Token;
    }]);

    var baseUrl = $("base").first().attr("href");
    module.constant('baseUrl', baseUrl);

    module.factory('PlayerParentService', ['API', '$http', '$location', '$timeout',
    function (API, $http, $location, $timeout) {
        //var userToken = localStorageService.getUserToken();
        //var _orgId = localStorageService.getOrgId();
        //var _myUserId = localStorageService.userId;
        var service = {
            setCurrentOrg: function (orgId, config) {
                if (!orgId && orgId === '0') {
                    return;
                }
                config = config || {};
                config.Reload = config.Reload || true;
                config.RedirectUrl = config.RedirectUrl || (baseURL + '/admin-c#/home');

                var roleList = JSON.parse(localStorage['_Roles'])['ROLELIST'];
                var org = global.getMatchedPropertyByProperty(roleList, 'OrganizationId', orgId, null);

                localStorage['_OrgId'] = org['OrganizationId'];
                localStorage['_GoverningOrg'] = org['GoverningOrganization'];
                localStorage['_OrgTimezone'] = org['TimeZone'];
                localStorage['_OrgSeasonId'] = org['OrgSeasons'].length > 0 ? org['OrgSeasons'][0].SeasonId : 0;
                localStorage['_OrgSportsId'] = org['SportsId'];
                localStorage['_OrgSportsName'] = org['SportsLookupName'];
                localStorage['_IsParentOrg'] = org['IsParentOrg'];
                localStorage['_OrgLogo'] = org['OrganiztionLogo'] || "";
                localStorage['_OrgTypeLookupName'] = org['OrgTypeLookupName'];

                $.get(baseURL + '/User/SetOrgRole/' + org['RoleName']).success(function (data) {
                    if (config.Reload) {
                        $timeout(function () { location.reload(); }, 199);
                    }
                    else {
                        config.RedirectUrl = config.RedirectUrl || (baseURL + '/admin-c#/home');
                        location.assign(config.RedirectUrl);
                        $timeout(function () { location.reload(); }, 199);
                    }
                });
            },
            setUserSession: function (params) {
                return $.post(baseURL + "/User/SetUserSession", params);
            },
            getGetChildList: function (userId) {
                return API.get("/Parent/GetListParentPlayerMaped");
            },
            getPlayerActiveLicense: function () {
                return API.get("/License/PlayerActiveLicenseGet");
            },
        };
        return service;
    }]);

    module.controller('PlayerAndParentCtrl', ['$scope', 'API', function ($scope, API) {
        $scope.userType = localStorage._UserType;
    }]);

    module.controller('PlayerNotificationCtrl', ['$scope', '$http', 'API', '$location', function ($scope, $http, API, $location) {

        var username = localStorage._Username;
        var hubNotify = $.connection.notificationHub;
        $.connection.hub.url = apiBaseURL + "/signalr";
        $.connection.hub.start().done(function () {
            hubNotify.server.subscribe(username);
        });

        $scope._notif = {
            NotifCount: 0,
            ShortMessage: '',
            MessageDetail: '',
        };

		var getNotificationCount = function (username) {
			API.get("/Notification/GetNotificationCount/" + username).then(function (data) {
				if (data != null && data != undefined && data != '') {
					$scope._notif.NotifCount = data;
					if (data > 999) {
						$scope._notif.NotifCount ="999+";
					}
				}
			});
		};
        getNotificationCount(username);
        hubNotify.client.UpdateNotificationCount = function (count) {
			$scope._notif.NotifCount = count;
			if (count > 999) {
				$scope._notif.NotifCount = "999+";
			}

            $scope.$apply();
        };

        var notificationData = function () {
            API.get('/Notification/GetUnreadNotifMessages/').then(function (data) {
				$scope.shortNotificationList = data;
			if (data > 999) {
					$scope.shortNotificationList = "999+";
				}
            });
        };
        // notificationData();
        $scope.getNotificationList = function () {
            notificationData();
        };

        var ShortMessageId = [];

        var DetailsByShortNotification = function (ShortMessageId) {
            API.get('/Notification/MarkNotifAsRead?' + ShortMessageId).then(function (data) {
                /// alert(JSON.stringify(data));
                $scope.DetailNotification = data;
                notificationData();
                $('#notification-details').modal('show');

            });
        };

        $scope.ReadDetailsNotification = function (NotificationId) {
            ShortMessageId = [];
            ShortMessageId.push(NotificationId);

            var myParam = "";
            for (var i = 0; i < ShortMessageId.length; i++) {
                myParam += "&nos=" + ShortMessageId[i];
            }
            myParam = myParam.substring(1, myParam.length);
            DetailsByShortNotification(myParam);
        };

        $scope.deleteNotifiction = function (notificationId) {
            deleteMutipleNotification = [];
            deleteMutipleNotification.push(notificationId);

            var myParam = "";
            for (var i = 0; i < deleteMutipleNotification.length; i++) {
                myParam += "&nos=" + deleteMutipleNotification[i];
            }
            myParam = myParam.substring(1, myParam.length);

            if (confirm('Do you want to delete?')) {
                API.delete("/Notification/DeleteNotification?" + myParam).then(function (data) {

                });
            }
        };

		$scope.redirectAccToNotification = function (n) {
			var url = "", params = null;
			if (n.Module === 'Scheduler') {
				url = "/user-p#/event";
				params = {
					type: "user-p",
					eid: n.Action
				};
			}

			if (url) {
				url = baseURL + url + (params ? global.objectToQueryString(params) : "");
				location.assign(url);
				$("#notification-details").modal('hide');
			}
		};

    }]);

    module.controller('MsgNotificationCtrl', ['$scope', 'API', function ($scope, API) {

        $scope._inboxMsg = [];
        $scope.unreadMsgCount ="";

		$scope.getInboxMsg = function () {
			API.get('/Message/GetInbox?IsRead=false&PageNumber=1&PageSize=3').then(function (data) {
				if (data !== undefined && data !== null) {
					$scope._inboxMsg = data['InboxMessageList'];
					if (data['InboxMessageList'] > 999) {
						$scope._inboxMsg = "999+";
					}
				}
			});
		};

		$scope.gotoMsgDetail = function (guid) {
			if (localStorage._UserType === 'Coach') {
				if (location.pathname === '/CoachProfile/Messages') {
					var scope = angular.element($("#messageContent")).scope();
					scope._getMsgDetail(guid, 'inbox');

				}
				else {
					location.assign(baseURL + '/CoachProfile/Messages#inbox#' + guid);
				}
			}
			else if (localStorage._UserType === 'Player') {

				// var scope = angular.element($("#messageContent")).scope();
				// scope._getMsgDetail(guid, 'inbox');
				// scope.$apply();
				// // alert(JSON.stringify(scope.recipientListPush));

				// location.assign(baseURL + '/PlayerProfile/Messages#inbox#' + guid);
				window.location = baseURL + '/user-p#/messageplayer?inbox=' + guid;
			}
		};

		$scope._gotoMessages = function () {
			if (localStorage._UserType === 'Coach') {
				location.assign(baseURL + '/CoachProfile/Messages');
			}
			else if (localStorage._UserType === 'Player') {
				window.location = baseURL + '/user-p#/messageplayer';
				//location.assign(baseURL + '/PlayerProfile/Messages');
			}
		};

        var getUnreadMessageCount = function () {
			API.get('/Message/GetUnreadMessageCount').then(function (data) {


				if (data !== null && data['UnreadCount'] !== undefined) {

					console.log(data['UnreadCount']);
					if (data['UnreadCount'] > 999) {
						$scope.unreadMsgCount = "999+";
					} else {
						$scope.unreadMsgCount = data['UnreadCount'];
					}
					

                }
            });
        };
        getUnreadMessageCount();

        var username = localStorage._Username;
        var hubMsg = $.connection.messageHub;
        $.connection.hub.url = apiBaseURL + "/signalr";
        $.connection.hub.start().done(function () {
            hubMsg.server.subscribe(username);
        });

		hubMsg.client.UpdatePrivateMessageNotificationCount = function (count) {
			$scope.unreadMsgCount = count;


			if (count > 999) {
				$scope.unreadMsgCount = " 999+ ";
			} else {
				$scope.unreadMsgCount = count;
			}



			$scope.$apply();
		};
    }]);

    module.controller('InvitationRequestCtrl', ['$scope', 'API', function ($scope, API) {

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
			$scope._inviteReq.invitationCount = count;
			if (count > 999) {
				$scope._inviteReq.invitationCount = "999+";
			}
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

    module.controller('LogoutCtrl', ['$scope', '$http', function ($scope, $http) {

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

    module.controller('PlayerSportsBarCtrl', ['$scope', 'API', '$timeout', function ($scope, API, $timeout) {

        var sportsList = [];
        var _sportsID = 0;
        $scope._selectedSports = null;
        $scope._sportsList = [];

        var setSportsBar = function () {
            $scope._sportsList = sportsList;
            $scope._selectedSports = global.getMatchedPropertyByProperty(sportsList, 'SportsId', _sportsID, null);
            try {
                var index = global.getMatchedIndexByObject(sportsList, 'SportsId', _sportsID);
                $scope._sportsList.splice(index, 1);
            } catch (e) {
                console.log(e);
            }
        };

        try {
            sportsList = JSON.parse(localStorage['_PlayerSports']);
            //console.log(JSON.stringify(sportsList));
            _sportsID = localStorage['_SelectedSportsId'];
            if (_sportsID && _sportsID !== '0') {
                _sportsID = parseInt(_sportsID);
                setSportsBar();
            }
        } catch (e) {
            console.log(e);
        }

        $scope.handleSportsChange = function (sports) {
            localStorage['_SelectedSportsId'] = sports.SportsId;
            localStorage['_SelectedSportsName'] = sports.SportsName;

            setTimeout(function () {
                if (localStorage['_SelectedSportsName'] === 'Physical Education') {
                    location.assign(baseURL + "/user-p#/activitylogentry");
                    location.reload();
                }
                else {
                    location.reload();
                }
            }, 500);
        }

    }]);

    module.controller('PlayerPaymentBalanceCtrl', ['$scope', 'API', function ($scope, API) {

        $scope.playerPaymentBalance = 0;
        var getPlayerCurrentBalance = function () {
            API.get("/License/GetPlayerCurrentBill/").then(function (data) {
                if (data.Data) {
                    if (data.Data.TotalDueBalance) {
                        $scope.playerPaymentBalance = data.Data.TotalDueBalance;
                    }
                    else {
                        $scope.playerPaymentBalance = 0;
                    }
                }
            });
        }
        getPlayerCurrentBalance();

    }]);

    module.controller('PlayerParentCtrl', ['$scope', 'API', 'PlayerParentService', '$timeout', 'PlayerParent', function ($scope, API, PlayerParentService, $timeout, PlayerParent) {

        //Parent 
        var childList = [];
        $scope._selectedChild = null;
        $scope._childList = [];
        $scope._selectedChildName = "";
        try {
            childList = JSON.parse(localStorage['_ChildList']);
            $scope._childList = childList;
            $scope._selectedChildName = localStorage['_SelectedChlidName'];

        } catch (e) {
            console.log(e);
        }
        $scope.handleChildChange = function (item) {
            localStorage['_SelectedChlidName'] = item.PlayerFullName;
            localStorage['_SelectedChlidUserId'] = item.UserId;
            $scope._selectedChildName = localStorage['_SelectedChlidName'];
            if (item.SPORTSLIST.length > 0) {
                localStorage._SportsList = JSON.stringify(item.SPORTSLIST);
                localStorage['_SelectedSportsId'] = item.SPORTSLIST[0].SportsId;
                localStorage['_SelectedSportsName'] = item.SPORTSLIST[0].SportsName;
            }
            $timeout(function () {
                location.reload();
            }, 500);
        };

        //Parent Sports
        var sportsList = [];
        var _sportsID = 0;
        $scope._selectedSports = null;
        $scope._sportsList = [];

        var setSportsBar = function () {
            $scope._sportsList = sportsList;
            var _tempSportsId = localStorage['_SelectedSportsId'];
            $scope._selectedSports = global.getMatchedPropertyByProperty(sportsList, 'SportsId', _tempSportsId, null);
            //try {
            //    var index = global.getMatchedIndexByObject(sportsList, 'SportsId', _sportsID);
            //    $scope._sportsList.splice(index, 1);
            //} catch (e) {
            //    console.log(e);
            //}
        };

        try {
            sportsList = JSON.parse(localStorage['_SportsList']);
            setSportsBar();
        } catch (e) {
            console.log(e);
        }

        $scope.handleSportsChange = function (sports) {
            localStorage['_SelectedSportsId'] = sports.SportsId;
            localStorage['_SelectedSportsName'] = sports.SportsName;
            location.reload();
        }
        //End Parent Sports

    }]);

    angular.bootstrap($('#black-barOrgBarPlayer'), ['commomAppPlayer']);

})(angular.module('commomAppPlayer', ['angularMoment', 'ngSanitize', 'CommonModule', 'ngRoute']));