

(function () {

    var module = angular.module('privatelogin', []);

    var baseUrl = $("base").first().attr("href");
    module.constant('baseUrl', baseUrl);

    getQueryStringValue = function (key) {
        return unescape(window.location.search.replace(new RegExp("^(?:.*[&\\?]" + escape(key).replace(/[\.\+\*]/g, "\\$&") + "(?:\\=([^&]*))?)?.*$", "i"), "$1"));
    };
    
    module.controller('LoginCtrl', ['$scope', '$http', '$timeout', '$location', 'LicenseAndRoleService','PlayerParent',
        function ($scope, $http, $timeout, $location, LicenseAndRoleService, PlayerParent) {
        //return;
        var userName = getQueryStringValue('userid');
        var userPassword = getQueryStringValue('onetimepass');

        $scope.username = '';
        $scope.password = '';
        $scope.rememberMe = false;
        $scope.modelErrors = [];

        $scope.forgotPassword = function () {
            $location.url('/forgotpassword');
        }

        $scope.resendVerificationLink = function () {
            $location.url('/resendverificationLink');
        }

        $scope.gotoRegister = function () {
            $location.url('/register');
        }

        $scope.handleRememberMe = function () {
            $scope.rememberMe = $('#accPwd').prop('checked');
        }

        var cookie = global.docCookies.getItem('_Username');

        if (cookie !== undefined && cookie !== null && cookie !== '') {
            $scope.username = cookie;
            $scope.rememberMe = true;
            $('.checkbox').addClass('show');
            $('#accPwd').focus();
        }
        else {
            $('#username').focus();
        }

        var params = '';

        $scope.login = function () {
            
            $scope.username = userName;
            $scope.password = userPassword;

            try {

                $scope.modelErrors = [];
                if ($scope.username === '' || $scope.password === '') {
                    $scope.modelErrors.push("Username/Password cannot be empty.");
                    $(".error-msgLogin").show();
                    return;
                }

                if (localStorage['_Token'] !== undefined && localStorage['_Token'] !== null) {
                    $(".error-msgLogin").show();
                }

                var eventGuid = '';
                if (localStorage._EventGuid !== undefined && localStorage._EventGuid !== null) {
                    eventGuid = localStorage._EventGuid;
                }

                params = "grant_type=password&username=" + $scope.username + "&password=" + $scope.password + "&JoinEventGuid=" + eventGuid;

                $http({
                    url: tokenURL,
                    method: "POST",
                    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
                    data: params
                })
                .success(function (data, status, headers, config) {

                    global.clearLocalStorage();

                    localStorage._Token = data.access_token;
                    localStorage._Username = data.userName;
                    localStorage._RefreshToken = data.refresh_token;
                    localStorage._UserType = (data.UserType != null && data.UserType != undefined) ? data.UserType : '';

                    localStorage._TokenExpiresIn = data['expires_in'];
                    localStorage._TokenIssued = data['.issued'];
                    localStorage._TokenExpires = data['.expires'];
                    localStorage._IsProfileFilled = data['IsProfileFilled'];
                    localStorage._DaysLeft = data['DaysLeft'];
                    localStorage._FirstName = data['FirstName'];
                    localStorage._LastName = data['LastName'];

                    localStorage._UserId = data['UserId'];               
                    localStorage._OrgLogo = "";
                    localStorage._OrgLogoPublic = "";
                    localStorage._IsSuperUser = data["IsSuperUser"];
                    localStorage._AccountCreatedDate = data["AccountCreatedDate"] ? data["AccountCreatedDate"] : "";

                    var tempSportsJSON = [];
                    try {
                        tempSportsJSON = JSON.parse(data['PlayerSports']).SportsList;
                        localStorage._PlayerSports = JSON.stringify(tempSportsJSON);
                        global.setSportsStorage();
                    } catch (e) {
                        localStorage._PlayerSports = '';
                    }

                    if (data['ProfileImage'] && data['ProfileImage'] != null && data['ProfileImage'] != '') {
                        localStorage._ProfileImage = data['ProfileImage'];
                    }
                    else {
                        localStorage._ProfileImage = baseURL + '/Content/assets/images/ppn/user.jpg';
                    }

                    // set cookie to remeber username
                    if ($scope.rememberMe) {
                        global.docCookies.setItem('_Username', $scope.username, Infinity);
                    }
                    else {
                        global.docCookies.removeItem('_Username');
                    }

                    // redirect to dashboard
                    console.log('login success');

                    $timeout(function () {
                        //commonBlock.message('Authentication success..');
                        if (localStorage['_UserType'] == 'Coach') {
                            localStorage['_Roles'] = data['Roles'];
                            var rolelist = JSON.parse(data['Roles'])['ROLELIST'];
                            var currentRole = '';

                            var setCoachSession = function (selectedOrg) {
                                currentRole = currentRole || 'NotSet';
                                if (selectedOrg && selectedOrg["OrganizationId"]) {
                                    LicenseAndRoleService.getOrgActiveLicense(selectedOrg["OrganizationId"]).then(function (res) {
                                        res = res.Data;

                                        var input = {};
                                        if (res && res["LicenseTypeLookUpName"]) {

                                            var packageString = global.convertPackagesToString(res["LicensePackage"]);
                                            localStorage._LicenseType = res["LicenseTypeLookUpName"];
                                            localStorage._Packages = packageString;

                                            input = {
                                                LicenseType: res["LicenseTypeLookUpName"],
                                                RoleName: currentRole,
                                                Packages: packageString
                                            };
                                        }
                                        else {
                                            localStorage._LicenseType = "";
                                            localStorage._Packages = "";
                                            input = {
                                                LicenseType: "",
                                                RoleName: currentRole,
                                                Packages: ""
                                            };
                                        }

                                        LicenseAndRoleService.setUserSession(input).then(function (r) {

                                            //$.get(baseURL + '/User/SetOrgRole/' + currentRole).success(function (dataRole) {
                                            if (!data['IsFirstLogin']) {
                                                
                                                $http.defaults.headers.common.Authorization = 'Bearer ' + localStorage._Token;
                                                $http.get(apiURL + "/Register/GetDefaultEventId").then(function (res) {

                                                    if (eventMetaId && eventMetaId !== "0") {
                                                        window.location = baseURL + "/admin-c#/event?eid=" + eventMetaId;
                                                    }
                                                    else if (res > 0) {
                                                        localStorage._JoinToEventMetaId = res;
                                                        window.location = baseURL + "/admin-c#/event?eid=" + localStorage._JoinToEventMetaId;
                                                    }
                                                    else {
                                                        window.location = baseURL + "/admin-c#/playerhome";
                                                    }
                                                });
                                            }
                                            else {
                                                if (eventMetaId && eventMetaId !== "0") {
                                                    window.location = baseURL + "/admin-c#/event?eid=" + eventMetaId;
                                                }
                                                else {
                                                    window.location = baseURL + '/admin-c#/home';
                                                }
                                            }
                                        });
                                    });
                                }
                                else {
                                    var input = {
                                        LicenseType: "",
                                        RoleName: currentRole,
                                        Packages: ""
                                    };
                                    try {
                                        LicenseAndRoleService.setUserSession(input).then(function (res) {
                                            window.location = baseURL + "/admin-c#/home";
                                        });
                                    } catch (ex) {
                                        window.location = baseURL + "/admin-c#/home";
                                    }
                                }
                            }

                            if (rolelist.length > 0) {

                                var orgList, selectedOrg;

								var selectDefaultOrg = function () {
									var defaultOrganizationId = JSON.parse(localStorage._Roles)["DefaultOrganizationId"];
									var defaultOrganization = global.getMatchedListByProperty(rolelist, 'OrganizationId', defaultOrganizationId);
									if (defaultOrganization) {
										selectedOrg = defaultOrganization[0];
									}
									else {
										orgList = global.getMatchedListByProperty(rolelist, 'RoleName', 'Org_Admin');
										if (orgList) {
											var org = global.getMatchedPropertyByProperty(rolelist, 'IsParentOrg', true, null);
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
									}
                                }

                                var setLocalStorageOrg = function () {
                                    if (selectedOrg) {
                                        localStorage['_OrgId'] = selectedOrg['OrganizationId'];
                                        localStorage['_GoverningOrg'] = selectedOrg['GoverningOrganization'];
                                        localStorage['_OrgTimezone'] = selectedOrg['TimeZone'];
                                        localStorage['_OrgSeasonId'] = selectedOrg['OrgSeasons'].length > 0 ? selectedOrg['OrgSeasons'][0].SeasonId : 0;
                                        localStorage['_OrgSportsId'] = selectedOrg['SportsId'];
                                        localStorage['_OrgSportsName'] = selectedOrg['SportsLookupName'];
                                        localStorage['_IsParentOrg'] = selectedOrg['IsParentOrg'];
                                        localStorage['_OrgLogo'] = selectedOrg['OrganiztionLogo'] ? selectedOrg['OrganiztionLogo'] : "";
                                        localStorage['_OrgTypeLookupName'] = selectedOrg['OrgTypeLookupName'];
                                        currentRole = selectedOrg['RoleName'];
                                        //localStorage['_DaysLeft'] = selectedOrg['TrialRemainingDays'];
                                    }
                                }

                                selectDefaultOrg();
                                setLocalStorageOrg();
                                setCoachSession(selectedOrg);
                            }
                            else {
                                setCoachSession();
                            }                            
                        }
                        else {

                            if (localStorage['_UserType'] === 'Parent') {
                                var tempChildJSON = [];
                                var tempChildSportJSON = [];
                                try {
                                    tempChildJSON = JSON.parse(data['Childs']).PLAYERLIST;
                                    // alert(tempChildJSON);
                                    if (tempChildJSON && tempChildJSON.length > 0) {
                                        PlayerParent.setChildsAndSportsInStorage(tempChildJSON);
                                        $timeout(function () {
                                            window.location = baseURL + '/user-pr/#/playerhome/';
                                        }, 500);

                                    } else {
                                        window.location = baseURL + '/user-pr/#/parentland/';
                                    }
                                } catch (e) {
                                    console.log(e);
                                }
                            } else {

                                var eventMetaId = localStorage._JoinToEventMetaId;

                                if (!data['IsFirstLogin']) {

                                    $http.defaults.headers.common.Authorization = 'Bearer ' + localStorage._Token;
                                    $http.get(apiURL + "/Register/GetDefaultEventId").then(function (datae) {

                                        if (eventMetaId && eventMetaId !== "0") {
                                            window.location = baseURL + "/user-p#/event?eid=" + eventMetaId;
                                        }
                                        else if (datae > 0) {
                                            localStorage._JoinToEventMetaId = datae;
                                            window.location = baseURL + "/user-p#/event?eid=" + localStorage._JoinToEventMetaId;
                                        }
                                        else {
                                            window.location = baseURL + "/user-p#/playerhome";
                                        }
                                    });
                                } else {

                                    if (eventMetaId !== undefined && eventMetaId !== null && eventMetaId !== "") {
                                        window.location = baseURL + "/user-p#/event?eid=" + eventMetaId;
                                    }
                                    else {
                                        window.location = baseURL + '/user-p#/playerhome';
                                    }
                                }
                            }
                        }
                    }, 500);
                })
                .error(function (r, s) {

                    $scope.password = '';

                    $timeout(function () {

                        location.assign(baseURL + '/account/#/login');

                        if (r !== null) {
                            $scope.modelErrors.push(r.error_description);
                        }
                        else {
                            $scope.modelErrors.push("Internal server error");
                        }

                        $(".error-msgLogin").show();
                    }, 500);
                });
            } catch (e) {
                console.log(e);
            }
        };

        $scope.login();

        }]);

    /**** org coach role service ***/
    module.factory('LicenseAndRoleService', ['$http', function ($http) {
        var service = {
            setUserSession: function (params) {
                return $.post(baseURL + "/User/SetUserSession", params);
            },
            getOrgActiveLicense: function (orgId) {
                return $.ajax({
                    type: "GET",
                    url: apiURL + "/License/OrganizationActiveLicense/" + orgId + "/true",
                    dataType: 'json',
                    beforeSend: function (xhr) {
                        xhr.setRequestHeader('Authorization', 'Bearer ' + localStorage._Token);
                    }
                });
            },
            getPlayerActiveLicense: function () {
                return $.get("/License/PlayerLicenseGet");
            },
            hasRentalReservationPackage: function (psOrgId, redirectUrl) {
                var isCoachBasic = localStorage._LicenseType === 'coachbasic' ? true : false;
                var bool = false;
                if (!isCoachBasic && localStorage._Packages && localStorage._Packages.indexOf("rentalreservation") > -1) {
                    if (psOrgId && psOrgId !== '0') {
                        var org = global.getMatchedPropertyByProperty(JSON.parse(localStorage._Roles)["ROLELIST"], "OrganizationId", psOrgId);
                        if (org) {
                            bool = true;
                        }
                    }
                    else {
                        bool = true;
                    }
                }

                if (bool) {
                    window.open(redirectUrl, '_self');
                }
                else {
                    window.location = baseURL + '/admin-c#/errorReservation';
                }
            }
        };
        return service;
    }]);

    module.factory('PlayerParent', ['$http',  '$q', '$timeout', function ($http, $q, $timeout) {
        var service = {
            setChildsAndSportsInStorage: function (data) {
                if (data && data.length > 0) {
                    var defaultChildAndSport = null;
                    localStorage['_ChildList'] = JSON.stringify(data);
                    defaultChildAndSport = data[0];
                    if (defaultChildAndSport !== null) {
                        localStorage['_SelectedChlidName'] = defaultChildAndSport.PlayerFullName;
                        localStorage['_SelectedChlidUserId'] = defaultChildAndSport.UserId;
                        if (defaultChildAndSport.SPORTSLIST.length > 0) {
                            localStorage._SportsList = JSON.stringify(defaultChildAndSport.SPORTSLIST);
                            localStorage['_SelectedSportsId'] = defaultChildAndSport.SPORTSLIST[0].SportsId;
                            localStorage['_SelectedSportsName'] = defaultChildAndSport.SPORTSLIST[0].SportsName;
                        }
                    }
                }
            },
            refreshChildsInStorage: function (data, isSetDefault) {
                if (data && data.length > 0) {
                    localStorage['_ChildList'] = JSON.stringify(data);
                    if (!localStorage['_SelectedChlidUserId']) {
                        var childList = JSON.parse(localStorage['_ChildList']);
                        localStorage['_SelectedChlidName'] = childList[0].UserFullName;
                        localStorage['_SelectedChlidUserId'] = childList[0].UserId;
                    }
                } else {
                    localStorage.removeItem('_ChildList');
                    localStorage.removeItem('_SelectedChlidName');
                    localStorage.removeItem('_SelectedChlidUserId');
                }
            }
        };
        return service;
    }]);
    
})();