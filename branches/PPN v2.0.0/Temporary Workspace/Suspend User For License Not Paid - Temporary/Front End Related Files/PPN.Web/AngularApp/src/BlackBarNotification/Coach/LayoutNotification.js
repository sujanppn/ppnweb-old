
//Coach
(function (module) {

    module.run(['$http', function ($http) {
        $http.defaults.headers.common.Authorization = 'Bearer ' + localStorage._Token;
    }]);

    var baseUrl = $("base").first().attr("href");
    module.constant('baseUrl', baseUrl);

    module.controller('OrgBarCtrl', ['$scope', '$http', 'API', '$location', '$timeout', 'OrgRoleFactory',
        function ($scope, $http, API, $location, $timeout, OrgRoleFactory) {

            if (!localStorage['_Roles']) {
                logOut();
            }

            var roleList = JSON.parse(localStorage['_Roles'])['ROLELIST'];

            $scope._currentOrg = {};
            $scope._orgList = global.rolesArrayToTree(roleList); //roleList;

            $scope._selectedSeason = {};
            var _orgId = localStorage['_OrgId'];
            $scope._orgId = localStorage['_OrgId'];
            $scope._SeasonId = localStorage['_OrgSeasonId'];
            $scope._licenseDtl = {};

            if (localStorage['_OrgId'] && localStorage._OrgId !== '0') {

                try {
                    $scope._currentOrg = angular.copy(global.getMatchedPropertyByProperty(roleList, 'OrganizationId', parseInt(localStorage['_OrgId']), null));
                } catch (e) {
                    console.log(e);
                }

                try {
                    if ($scope._currentOrg !== null && $scope._currentOrg['OrganizationId'] > 0) {
                        var index = global.getMatchedIndexByObject(roleList, 'OrganizationId', $scope._currentOrg['OrganizationId']);
                    }

                } catch (e) {
                    console.log(e);
                }

                //$scope._orgList.splice(index, 1);

                if (localStorage['_OrgSeasonId'] && localStorage['_OrgSeasonId'] !== '0') {
                    if ($scope._currentOrg !== null && $scope._currentOrg.OrgSeasons.length > 0) {
                        $scope._selectedSeason = angular.copy(global.getMatchedPropertyByProperty($scope._currentOrg.OrgSeasons, 'SeasonId', parseInt(localStorage['_OrgSeasonId']), null));
                    }

                }
                else if ($scope._currentOrg !== null && $scope._currentOrg.OrgSeasons.length > 0) {
                    $scope._selectedSeason = angular.copy($scope._currentOrg.OrgSeasons[0]);
                }

                try {
                    if ($scope._currentOrg !== null && $scope._currentOrg.OrgSeasons.length > 0) {
                        var idx = global.getMatchedIndexByObject($scope._currentOrg.OrgSeasons, 'SeasonId', $scope._selectedSeason['SeasonId']);
                        $scope._currentOrg.OrgSeasons.splice(idx, 1);
                    }

                } catch (e) {
                    console.log(e);
                }
            }

            var getCurrentOrgLicense = function () {
                API.getWithParams("/License/OrganizationActiveLicense/" + _orgId + "/true").then(function (data) {
                    data = data.Data;
                    if (data) {
                        var role = global.getMatchedPropertyByProperty(JSON.parse(localStorage._Roles).ROLELIST, 'OrganizationId', _orgId, 'RoleName');
                        if (role === 'Org_Admin') {
                            $('.show-license-tag').show();
                            if (data.IsTrial || data.LicenseTypeLookUpName === 'coachbasic') {
                                $('#upgradeLicenseShowHide').show();
                            } else {
                                $('#upgradeLicenseShowHide').hide();
                                if (!data.IsTrial && data.LicenseTypeLookUpName !== 'coachbasic') {
                                    $scope._licenseDtl = data;
                                }
                            }
                        }
                        else {
                            $('.show-license-tag').hide();
                        }
                    }
                });
            };

            if (_orgId && _orgId !== '0') {
                // getCurrentOrgLicense();
            }

            $scope.handleOrgChange = function (org) {

                if (localStorage['_OrgId'] == org['OrganizationId']) {
                    return;
                }

                localStorage['_OrgId'] = org['OrganizationId'];
                localStorage['_GoverningOrg'] = org['GoverningOrganization'];
                localStorage['_OrgTimezone'] = org['TimeZone'];
                localStorage['_OrgSeasonId'] = org['OrgSeasons'].length > 0 ? org['OrgSeasons'][0].SeasonId : 0;
                localStorage['_OrgSportsId'] = org['SportsId'];
                localStorage['_OrgSportsName'] = org['SportsLookupName'];
                localStorage['_IsParentOrg'] = org['IsParentOrg'];
                localStorage['_OrgLogo'] = org['OrganiztionLogo'] ? org['OrganiztionLogo'] : "";
                localStorage['_OrgTypeLookupName'] = org['OrgTypeLookupName'];

                API.get("/License/OrganizationActiveLicense/" + org['OrganizationId'] + "/true").then(function (res) {
                    res = res.Data;

                    var input = {};
                    if (res && res["LicenseTypeLookUpName"]) {
                        var packageString = global.convertPackagesToString(res["LicensePackage"]);
                        localStorage._LicenseType = res["LicenseTypeLookUpName"];
                        localStorage._Packages = packageString;

                        input = {
                            LicenseType: res["LicenseTypeLookUpName"],
                            RoleName: org['RoleName'],
                            Packages: packageString,
                            IsSuspended: res["ShouldBeSuspended"]
                        };
                    }
                    else {
                        localStorage._LicenseType = "";
                        localStorage._Packages = "";
                        input = {
                            LicenseType: "",
                            RoleName: org['RoleName'],
                            Packages: "",
                            IsSuspended: res["ShouldBeSuspended"]
                        };
                    }

                    //$.get(baseURL + '/User/SetOrgRole/' + org['RoleName']).success(function (data) {
                    $.post(baseURL + "/User/SetUserSession", input).success(function (data) {

                        //if (localStorage['_OrgTypeLookupName'] === 'trainingfacility' && org["EnableStationReservation"] && org["EnableStationReservation"] !== '0') {
                        //    location.assign(baseURL + '/admin-c#/reservation');
                        //    setTimeout(function () { location.reload(true); }, 500);
                        //} else
                        if (window.location.href.indexOf('/admin-c#/coachcalendar') > -1
                            || window.location.href.indexOf('/admin-c#/home') > -1
                            || window.location.href.indexOf('/admin-c#/messages') > -1
                            || window.location.href.indexOf('/admin-c#/invite') > -1
                            || window.location.href.indexOf('/admin-c#/allnotification') > -1
                            //|| window.location.href.indexOf('/admin-c#/programbuilder') > -1
                            || window.location.href.indexOf('/admin-c#/coachmyteams/') > -1
                            || window.location.href.indexOf('/admin-c#/evaluation/') > -1
                            //|| window.location.href.indexOf('admin-c#/orgrulesandsettings') > -1
                        ) {
                            setTimeout(function () { location.reload(true); }, 500);
                        }
                        else {
                            // window.location.href = baseURL + '/admin-c#/home';
                            location.assign(baseURL + '/admin-c#/home');
                            setTimeout(function () { location.reload(true); }, 500);
                        }
                        //setTimeout(function () { location.reload(true); }, 500);
                    });
                });//
            }

            // Seasons
            $scope.handleSeasonChange = function (season) {
                localStorage['_OrgSeasonId'] = season['SeasonId'];
                location.reload();
            }


            ////////////////////////////////////////////////////
            //InvitationRequestCtrl
            /////////////////////////////////////////////////////////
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
						if (data > 999) {
							$scope._inviteReq.invitationCount = "999+";
						}
                    }
                });
            }
            getPendingInvitationCount();

            var username = localStorage._Username;
            var hub;
            try {
                hub = $.connection.invitationHub;
                $.connection.hub.url = apiBaseURL + "/signalr";
                $.connection.hub.start().done(function () {
                    hub.server.subscribe(username);
                });

            } catch (e) {
                console.log(e);
            }

            try {
                hub.client.UpdateInvitationCount = function (count) {
					$scope._inviteReq.invitationCount = count;
					if (count > 999) {
						$scope._inviteReq.invitationCount = "999+";
					}
                    $scope.$apply();
                }
            } catch (e) {
                console.log(e);
            }

            var GetInvitationRequestList = function () {
                API.get('/Invitation/GetOrgPendingInvitationsV2').then(function (data) {
                    if (data && data['Data']) {
                        $scope.InviteRequestList = data['Data'];

                        var isCoach = localStorage._UserType === "Coach";
                        var isDisplayTeacher = isCoach ? (localStorage._OrgSportsName === "physicaleducation" || localStorage._OrgSportsName === "arts" || localStorage._OrgSportsName === "education") : (localStorage['_SelectedSportsName'] === "Physical Education" || localStorage['_SelectedSportsName'] === "Arts" || localStorage['_SelectedSportsName'] === "Education");
                        if (isDisplayTeacher) {
                            angular.forEach($scope.InviteRequestList, function (item, key) {
                                item.JoinType = "Teacher";
                            });
                        }

                    }
                });
            };

            GetInvitationRequestList();

            $scope.getRequestList = function () {
                if ($scope._inviteReq.invitationCount !== 0) {
                    GetInvitationRequestList();
                }
            };
            $scope.acceptRequest = function (giud) {
                API.get('/Join/ByInvite/' + giud).then(function (result) {
                    getPendingInvitationCount();
                    if (localStorage._UserType === 'Coach') {
                        API.get('/CoachProfile/GetRoles').then(function (data) {
                            localStorage['_Roles'] = JSON.stringify(data['data']);
                            var rolelist = data['data']['ROLELIST'];
                            var currentRole = '';

                            if (rolelist.length > 0) {
                                var orgList = global.getMatchedListByProperty(rolelist, 'RoleName', 'Org_Admin');
                                var selectedOrg = {};

                                if (orgList !== undefined && orgList !== null) {

                                    var org = global.getMatchedPropertyByProperty(rolelist, 'IsPrimary', true, null);
                                    if (org !== null) {
                                        //Load primary organization
                                        selectedOrg = org;
                                    }
                                    else if (orgList.length > 0) {
                                        //Load 1st organizagtion with Org_Admin role
                                        selectedOrg = orgList[0];
                                    }
                                }
                                else {
                                    //Load 1st associate organization
                                    selectedOrg = rolelist[0];
                                }

                                if (selectedOrg) {
                                    localStorage['_OrgId'] = selectedOrg['OrganizationId'];
                                    localStorage['_GoverningOrg'] = selectedOrg['GoverningOrganization'];
                                    localStorage['_OrgTimezone'] = selectedOrg['TimeZone'];
                                    localStorage['_OrgSeasonId'] = selectedOrg['OrgSeasons'].length > 0 ? selectedOrg['OrgSeasons'][0].SeasonId : 0;
                                    localStorage['_OrgSportsId'] = selectedOrg['SportsId'];
                                    localStorage['_OrgSportsName'] = selectedOrg['SportsLookupName'];
                                    localStorage['_IsParentOrg'] = selectedOrg['IsParentOrg'];
                                    localStorage['_OrgLogo'] = selectedOrg['OrganiztionLogo'] ? selectedOrg['OrganiztionLogo'] : "";
                                    currentRole = selectedOrg['RoleName'];
                                }

                                $.get(baseURL + '/User/SetOrgRole/' + currentRole).success(function (data) {
                                    setTimeout(function () { location.reload(); }, 500);
                                });
                            }

                        });
                    }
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


            ////////////////////////////////////////////
            //Msg Notification Ctrl
            ////////////////////////////////////////////////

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
				
            $scope.getInboxMsg();
			$scope.gotoMsgDetail = function (guid) {
				if (localStorage._UserType === 'Coach') {
					// location.assign(baseURL + '/CoachProfile/Messages#inbox#' + guid);
					window.location = baseURL + '/admin-c#/messages?inbox=' + guid;
				}
			};

			$scope._gotoMessages = function () {
				if (localStorage._UserType === 'Coach') {
					// location.assign(baseURL + '/CoachProfile/Messages');
					window.location = baseURL + '/admin-c#/messages';
				}
				else if (localStorage._UserType === 'Player') {
					location.assign(baseURL + '/PlayerProfile/Messages');
				}
			};

            var getUnreadMessageCount = function () {
                API.get('/Message/GetUnreadMessageCount').then(function (data) {
                    if (data !== null && data['UnreadCount'] !== undefined) {
						
						if (data['UnreadCount'] > 999) {
							$scope.unreadMsgCount = "999+";
						} else {
							$scope.unreadMsgCount = data['UnreadCount'];
						}
                    }
                });
            };

            getUnreadMessageCount();

            //var username = localStorage._Username;
            var hubMsg;
            try {
                hubMsg = $.connection.messageHub;
                $.connection.hub.url = apiBaseURL + "/signalr";
                $.connection.hub.start().done(function () {
                    hubMsg.server.subscribe(username);
                });

            } catch (e) {
                console.log(e);
            }

            try {
                hubMsg.client.UpdatePrivateMessageNotificationCount = function (count) {
					$scope.unreadMsgCount = count;
					if (count > 999) {
						$scope.unreadMsgCount = "999+";
					}
                    $scope.$apply();
                }
            } catch (e) {
                console.log(e);
            }


            /////////////////////////////////////////////////////
            ////CoachNotificationCtrl
            //////////////////////////////////////////////////////////////

            //var username = localStorage._Username;
            var hubNotifi;
            try {
                hubNotifi = $.connection.notificationHub;
                $.connection.hub.url = apiBaseURL + "/signalr";
                $.connection.hub.start().done(function () {
                    hubNotifi.server.subscribe(username);
                });

            }
            catch (e) {
                console.log(e);
            }

            $scope._notif = {
                NotifCount: 0,
                ShortMessage: '',
                MessageDetail: ''
            };

            var getNotificationCount = function (username) {

                API.get("/Notification/GetNotificationCount/" + username).then(function (data) {
                    if (data !== null && data !== undefined && data !== '') {
						$scope._notif.NotifCount = data;
						if (data > 999) {
							$scope._notif.NotifCount = " 999+";
						}
                    }
                });
            };

            getNotificationCount(username);


            try {
                hubNotifi.client.UpdateNotificationCount = function (count) {
                    $scope._notif.NotifCount = count;
                    if (count > 999) {
                        $scope._notif.NotifCount = "999+";
                    }
                    $scope.$apply();
                };
            } catch (e) {
                console.log(e);
            }

            var notificationData = function () {
                API.get('/Notification/GetUnreadNotifMessages').then(function (data) {

					$scope.shortNotificationList = data;
					if (data > 999) {
						$scope.shortNotificationList = " 999+";
					}

                });
            };
            $scope.getNotificationList = function () {

                notificationData();
            };
            $scope.getNotificationList();
            var ShortMessageId = [];
            var DetailsByShortNotification = function (ShortMessageId) {
                API.get('/Notification/MarkNotifAsRead?' + ShortMessageId).then(function (data) {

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
            //$('#notification-details').modal('show');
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

            //Redirect according to notification
            var loadOrgNotificationPage = function (org, redirectUrl) {

                if (localStorage['_OrgId'] == org['OrganizationId']) {
                    return;
                }

                localStorage['_OrgId'] = org['OrganizationId'];
                localStorage['_GoverningOrg'] = org['GoverningOrganization'];
                localStorage['_OrgTimezone'] = org['TimeZone'];
                localStorage['_OrgSeasonId'] = org['OrgSeasons'].length > 0 ? org['OrgSeasons'][0].SeasonId : 0;
                localStorage['_OrgSportsId'] = org['SportsId'];
                localStorage['_OrgSportsName'] = org['SportsLookupName'];
                localStorage['_IsParentOrg'] = org['IsParentOrg'];
                localStorage['_OrgLogo'] = org['OrganiztionLogo'] ? org['OrganiztionLogo'] : "";
                localStorage['_OrgTypeLookupName'] = org['OrgTypeLookupName'];

                API.get("/License/OrganizationActiveLicense/" + org['OrganizationId'] + "/true").then(function (res) {
                    res = res.Data;
                    var input = {};
                    if (res && res["LicenseTypeLookUpName"]) {
                        var packageString = global.convertPackagesToString(res["LicensePackage"]);
                        localStorage._LicenseType = res["LicenseTypeLookUpName"];
                        localStorage._Packages = packageString;

                        input = {
                            LicenseType: res["LicenseTypeLookUpName"],
                            RoleName: org['RoleName'],
                            Packages: packageString,
                            IsSuspended: res["ShouldBeSuspended"]
                        };
                    }
                    else {
                        localStorage._LicenseType = "";
                        localStorage._Packages = "";
                        input = {
                            LicenseType: "",
                            RoleName: org['RoleName'],
                            Packages: "",
                            IsSuspended: res["ShouldBeSuspended"]
                        };
                    }
                    $.post(baseURL + "/User/SetUserSession", input).success(function (data) {
                        location.assign(redirectUrl);
                        setTimeout(function () { location.reload(true); }, 500);
                    });
                });
            };

            $scope.redirectAccToNotification = function (n) {
                var url = "", params = null;
                var orgId = (localStorage._OrgId && localStorage._OrgId !== '0') ? parseInt(localStorage._OrgId) : "";
                var seasonId = (localStorage._OrgSeasonId && localStorage._OrgSeasonId !== '0') ? parseInt(localStorage._OrgSeasonId) : "";

                if (n.Module === 'UserSurvey') {
                    url = "/admin-c#/reportsurvey";
                    params = {
                        usid: n.Action,
                        orgid: n.OrgId,
                        sid: n.SeasonId
                    };
                }
                else if (n.Module === 'Scheduler') {
                    url = "/admin-c#/event";
                    params = {
                        type: "user-c",
                        eid: n.Action
                    };
                }

                if (url) {
                    url = baseURL + url + (params ? global.objectToQueryString(params) : "");

                    if (orgId === n.OrgId) { // && seasonId === n.SeasonId) {
                        location.assign(url);
                        $("#notification-details").modal('hide');
                    }
                    else {
                        var org = global.getMatchedPropertyByProperty(JSON.parse(localStorage._Roles)["ROLELIST"], "OrganizationId", n.OrgId);
                        loadOrgNotificationPage(org, url);
                    }
                }
            };

            //$scope.ShowAllNotification = function () {
            //    location.assign(baseURL + '/CoachProfile/ShowAllNotification');
            //};


            //////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
            //MyOrgCtrl
            /////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
            var orgList = JSON.parse(localStorage._Roles)['ROLELIST'];

            $scope.gotoMyOrganization = function () {

                var myOrg = global.getMatchedPropertyByProperty(orgList, 'IsPrimary', true, null);
                var defaultOrganizationId = JSON.parse(localStorage._Roles)['DefaultOrganizationId'];
                if (defaultOrganizationId > 0) {
                    var defOrg = global.getMatchedPropertyByProperty(orgList, 'OrganizationId', defaultOrganizationId, null);
                    if (defOrg.RoleName == "Org_Admin") {
                        myOrg = defOrg;
                    }
                } 

                var redirectURL = baseURL + '/admin-c#/organization?orgid=';
                var reloadPage = false;
                if (location.href.indexOf('organization?orgid=') > 0) {
                    reloadPage = true;
                }

                if (myOrg !== undefined && myOrg !== null) {
                    localStorage['_OrgId'] = myOrg['OrganizationId'];
                    localStorage['_GoverningOrg'] = myOrg['GoverningOrganization'];
                    localStorage['_OrgTimezone'] = myOrg['TimeZone'];
                    localStorage['_OrgSeasonId'] = myOrg['OrgSeasons'].length > 0 ? myOrg['OrgSeasons'][0].SeasonId : 0;
                    localStorage['_OrgSportsId'] = myOrg['SportsId'];
                    localStorage['_OrgSportsName'] = myOrg['SportsLookupName'];
                    localStorage['_IsParentOrg'] = myOrg['IsParentOrg'];
                    localStorage['_OrgLogo'] = myOrg['OrganiztionLogo'] ? myOrg['OrganiztionLogo'] : "";

                    $.get(baseURL + '/User/SetOrgRole/' + myOrg['RoleName']).success(function (data) {
                        window.location = redirectURL + localStorage['_OrgId'];

                        location.reload();

                    });
                }
                else {
                    localStorage['_OrgId'] = '0';
                    localStorage['_GoverningOrg'] = '';
                    localStorage['_OrgTimezone'] = '';
                    localStorage['_OrgSeasonId'] = '0';
                    localStorage['_OrgSportsId'] = '';
                    localStorage['_OrgSportsName'] = '';
                    localStorage['_OrgLogo'] = "";
                    window.location = redirectURL + localStorage['_OrgId'];

                    location.reload();

                }
            };



            /////////////////////////////////////////////////////////////////////////////////////////////////////
            //LogoutCtrl
            //////////////////////////////////////////////////////////////////////////////////////////////////////////

            function logOut() {
                global.clearLocalStorage();

                if (location.pathname == 'Web/Home') {
                    location.reload();
                }
                else {
                    location.assign(baseURL + '/Web/Home');
                }
            }

            function sessionTimeout() {
                global.clearLocalStorage();

                if (location.pathname == '/account/' || location.pathname == 'Web/Home' || location.pathname == '/' || location.pathname == '') {
                    location.reload();
                }
                else {
                    alert('Your session have expired. Please login to continue..');

                    location.assign(baseURL + '/account/#/login');
                }
            }

            $scope.logout = function () {
                logOut();
            };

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
            };

            $scope.isLoggedIn = function () {
                return (typeof localStorage._Token === "undefined" || localStorage._Token === null);
            };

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
            };

            $scope.orgPaymentBalance = 0;
            $scope.showBalanceDue = false;
            var getOrgCurrentBill = function () {
                var role = "";
                try {
                    role = global.getMatchedPropertyByProperty(JSON.parse(localStorage._Roles).ROLELIST, 'OrganizationId', _orgId, 'RoleName');
                } catch (e) {
                    console.log(e);
                }

                if (role === 'Org_Admin') {
                    $scope.showBalanceDue = true;
                    //API.get("/License/GetOrgCurrentBill/" + _orgId).then(function (data) {
                    //    if (data.Data) {
                    //        if (data.Data.TotalDueBalance) {
                    //            $scope.orgPaymentBalance = data.Data.TotalDueBalance;
                    //        }
                    //        else {
                    //            $scope.orgPaymentBalance = 0;
                    //        }
                    //    }
                    //});
                }
                else {
                    $scope.showBalanceDue = false;
                }
            };
            getOrgCurrentBill();

            $scope.isDefaultOrg = false;
            var org = JSON.parse(localStorage._Roles)["DefaultOrganizationId"];
            if (org == localStorage._OrgId) {
                $scope.isDefaultOrg = true;
            }

            $scope.totalOrgCount = JSON.parse(localStorage._Roles)["ROLELIST"].length;

            $scope.defaultOrgUpdate = function () {
                var orgId = localStorage._OrgId;
                if (!$scope.isDefaultOrg)
                    orgId = 0;
                var model = {
                    ActionFor: 'O',
                    DefaultOrganizationId: orgId
                };
                var config = {
                    ShowSuccessMessage: false
                };
                API.post("/Settings/UserDefaultSettingUpdate", model, config).then(function (data) {
                    OrgRoleFactory.reloadCoachRoles(localStorage._OrgId, { Reload: true });
                });

            };
            // Reload my roles
            $scope.reloadCoachRoles = function () {
                OrgRoleFactory.reloadCoachRoles(localStorage._OrgId, { Reload: true });
            };

        }]);

    //WIP
    module.factory("NotificationActionHandler", [function () {
        var service = {
            redirectToAction: function (module, params) {
                var mapModuleToUrl = [{
                    Module: "UserSurvey",
                    Url: "/admin-c#/reportsurvey",
                    ParamsObj: {
                        usid: "",
                        orgid: "",
                        sid: ""
                    }
                }, {
                    Module: "Scheduler",
                    Url: "/admin-c#/event",
                    ParamsObj: {
                        type: "",
                        eid: ""
                    }
                }];

                var moduleObj = global.getMatchedPropertyByProperty(mapModuleToUrl, "Module", module);
                return redirectUrl = moduleObj.Url + global.objectToQueryString(params);
            }
        };
        return service;
    }]);

    module.factory('OrgRoleFactory', ['API', '$http', '$location', '$timeout',
        function (API, $http, $location, $timeout) {

            var service = {
                reloadCoachRoles: function (orgId, config) {
                    var org = null;
                    config = config || {};
                    config.Reload = config.Reload || false;

                    API.get('/organization/GetCurrentUserRoles', { ShowLoader: true }).then(function (d) {
                        if (d.Data && d.Data['ROLELIST']) {
                            localStorage['_Roles'] = JSON.stringify(d.Data);
                        }
                        var rolelist = d.Data['ROLELIST'];
                        if (rolelist.length > 0) {
                            if (orgId && orgId !== '0') {
                                org = global.getMatchedPropertyByProperty(rolelist, 'OrganizationId', orgId, null);
                            } else {
                                org = global.getMatchedPropertyByProperty(rolelist, 'IsPrimary', true, null); //when organization created first time.
                            }
                        }

                        if (org !== null) {
                            $.get(baseURL + '/User/SetOrgRole/' + org['RoleName']).success(function (res) {
                                localStorage['_OrgId'] = org['OrganizationId'];
                                localStorage['_GoverningOrg'] = org['GoverningOrganization'];
                                localStorage['_OrgTimezone'] = org['TimeZone'];
                                if (global.getMatchedPropertyByProperty(org['OrgSeasons'], "SeasonId", localStorage._OrgSeasonId) === null) {
                                    localStorage['_OrgSeasonId'] = org['OrgSeasons'].length > 0 ? org['OrgSeasons'][0].SeasonId : 0;
                                }
                                localStorage['_OrgSportsId'] = org['SportsId'];
                                localStorage['_OrgSportsName'] = org['SportsLookupName'];
                                localStorage['_IsParentOrg'] = org['IsParentOrg'];
                                localStorage['_OrgLogo'] = org['OrganiztionLogo'] || "";
                                localStorage['_OrgTypeLookupName'] = org['OrgTypeLookupName'];
                                if (config.Reload) {
                                    $timeout(function () {
                                        location.reload();
                                    }, 999);
                                }
                            });
                        }
                    });
                },
            };
            return service;
        }]);

    /* Manually bootstrap your app */
    angular.bootstrap($('#black-barOrgBar'), ['commomApp']);

})(angular.module('commomApp', ['angularMoment', 'ngSanitize', 'CommonModule', 'ngRoute']));