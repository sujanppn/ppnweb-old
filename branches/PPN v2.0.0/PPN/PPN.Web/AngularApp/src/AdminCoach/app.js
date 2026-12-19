
(function () {

    var app = angular.module('AdminCoachModuleSPA', [
        'chieffancypants.loadingBar',
        'ngRoute',
        'blockUI',
        'angularFileUpload',
        'ngSanitize',
        'angularMoment',
        'ui.knob',
        'CommonModule',
        'kendo.directives',
        'ngImgCrop',
        'mgcrea.ngStrap.button',
        'ngTagsInput',
        'ngAnimate',
        'ng-sortable',
        'mgcrea.ngStrap.tooltip',
        'multi-select',
        'inform',
        'showdown',
        'CommonMyAgendaModule',
        'CommonEventUnSubscribeModule',
        'ProgramBuilderModule',
        'ProgramExecuteModule',
        'CoachPublicProfileModule',
        'PlayerPublicProfileModule',
        'ContractModule',
        'RedirectPageModule',
        'SurveyModule',
        'LocationModule',
        'ProgramEvaluationModule',
        'AuthServices',
        'BasicPrimitives',
        'SearchModule',
        'GroupMemberListModel',
        'credit-cards',
        'ngJsonExportExcel',
        'OrgPublicProfileModule',
        'youtube-embed',
        'PlayYoutubeVideoModule',
        'ProfileVideoPlay',
        'ProfileImagePreview',
        'PlayerActivityPrintModule',
        'PlayerImageUpload',
        'PlayerDocumentUpload',
        'PlayerProfileVideoUpload',
        'ngclipboard',
        'ChatAppModule',
        'HitterHandicapModule',
        //'PlayerActivityLogModule',
        'ui.bootstrap.contextMenu',
        'PartnerModule'
    ]);

    var baseUrl = $('base').first().attr("href");
    app.constant('baseUrl', baseUrl);

    app.run(['$http', '$rootScope', '$location', 'PermissionService', 'localStorageService', '$timeout',
        function ($http, $rootScope, $location, PermissionService, localStorageService, $timeout) {

            $http.defaults.headers.common.Authorization = 'Bearer ' + localStorage._Token;

            $rootScope.$on('$routeChangeSuccess', function (e, current, pre) {

                $('#cssmenu').removeClass('open');

                //to avoid overlay in back btn 

                $('body').removeClass('affix');
                $('.slider-overlay').css({ 'display': 'none' });
                global.openedSliderQue = [];

                //if no org, reminder message
                if ((localStorage['_OrgId'] && localStorage['_OrgId'] !== '0') || $location.absUrl().indexOf("orgsetupwizard") > -1) {
                    $("#org-setup-alert").css("display", "none");
                }
                else {
                    $("#org-setup-alert").css("display", "block");
                }

                // to change coach and player label into teacher and student respectively
                setTimeout(function () {
                    global.changeCoachPlayerIntoTeacherStudent();
                }, 2000);

                if (localStorage._RequirePswChange === true || localStorage._RequirePswChange === 'true') {
                    $timeout(function () {
                        if (current.$$route.originalPath === '/home/') {
                            $('#change-passwordtrigger').find('a').trigger('click');
                        }
                    }, 2000);
                }
            });

            $rootScope.$on('$routeChangeStart', function (event, next) {
                //console.log(next.$$route.originalPath.replace(/\//g, ''));
                //console.log(PermissionService.hasPermission(next.$$route.originalPath.replace(/\//g, ''), null, { AccessMenu: true }));
                if (!PermissionService.hasPermission(next.$$route.originalPath.replace(/\//g, ''), null, { AccessMenu: true })) {
                    event.preventDefault();
                    $location.url('/error404');
                }
            });

            //rootscope variables
            global.rootScopeCommonDefaults($rootScope);

            $rootScope.rs_IsOrgAdmin = localStorageService.isOrgAdmin(localStorageService.getOrgId());

        }]);

    app.filter('yesNo', [function () {
        return function (boolean) {
            return boolean ? 'Yes' : 'No';
        };
    }]);

    //Permission service
    app.factory("PermissionService", [function () {

        var permissionJson = [
            {
                PermissionName: "ProgramExecute",
                ModuleName: "ProgramExecute",
                Permissions: {
                    Read: true,
                    Create: true,
                    Update: true,
                    Delete: true
                }
            },
            {
                PermissionName: "ProgramSchedule",
                ModuleName: "ProgramBuilder",
                Permissions: {
                    Read: true,
                    Create: true,
                    Update: true,
                    Delete: true
                }
            },
            {
                PermissionName: "TeamRosterPrint",
                ModuleName: "TeamRoster",
                Permissions: {
                    Read: true,
                    Create: true,
                    Update: true,
                    Delete: true
                }
            },
            {
                PermissionName: "GameRosterPrint",
                ModuleName: "GameRoster",
                Permissions: {
                    Read: true,
                    Create: true,
                    Update: true,
                    Delete: true
                }
            },
            {
                PermissionName: "GameStats",
                ModuleName: "GameManagement",
                Permissions: {
                    Read: true,
                    Create: true,
                    Update: true,
                    Delete: true
                }
            },
            {
                PermissionName: "EventImage",
                ModuleName: "EventScheduler",
                Permissions: {
                    Read: true,
                    Create: true,
                    Update: true,
                    Delete: true
                }
            },
            {
                PermissionName: "EventDocument",
                ModuleName: "EventScheduler",
                Permissions: {
                    Read: true,
                    Create: true,
                    Update: true,
                    Delete: true
                }
            },
            {
                PermissionName: "SendMessageEventAttendees",
                ModuleName: "EventScheduler",
                Permissions: {
                    Read: true,
                    Create: true,
                    Update: true,
                    Delete: true
                }
            },
            {
                PermissionName: "UploadPlayerVideos",
                ModuleName: "PlayerProfile",
                Permissions: {
                    Read: true,
                    Create: true,
                    Update: true,
                    Delete: true
                }
            },
            {
                PermissionName: "UploadPlayerImages",
                ModuleName: "PlayerProfile",
                Permissions: {
                    Read: true,
                    Create: true,
                    Update: true,
                    Delete: true
                }
            },
            {
                PermissionName: "MessageFromPlayerPublicProfile",
                ModuleName: "PlayerPublicProfile",
                Permissions: {
                    Read: true,
                    Create: true,
                    Update: true,
                    Delete: true
                }
            },
            {
                PermissionName: "Survey",
                ModuleName: "Survey",
                Permissions: {
                    Read: true,
                    Create: true,
                    Update: true,
                    Delete: true
                }
            },
            {
                PermissionName: "TakeEventAttendance",
                ModuleName: "EventScheduler",
                Permissions: {
                    Read: true,
                    Create: true,
                    Update: true,
                    Delete: true
                }
            },
            {
                PermissionName: "DiscountCodes",
                ModuleName: "EventScheduler",
                Permissions: {
                    Read: true,
                    Create: true,
                    Update: true,
                    Delete: true
                }
            },
            {
                PermissionName: "EventPublicUrl",
                ModuleName: "EventScheduler",
                Permissions: {
                    Read: true,
                    Create: true,
                    Update: true,
                    Delete: true
                }
            },
            {
                PermissionName: "EventReminder",
                ModuleName: "EventScheduler",
                Permissions: {
                    Read: true,
                    Create: true,
                    Update: true,
                    Delete: true
                }
            }
        ];

        var coachMenuJson = [
            {
                PermissionName: "groups",
                ModuleName: "Menu",
                Permissions: {
                    Read: true,
                    Create: true,
                    Update: true,
                    Delete: true
                }
            },
            {
                PermissionName: "organizationsuborg",
                ModuleName: "Menu",
                Permissions: {
                    Read: true,
                    Create: true,
                    Update: true,
                    Delete: true
                }
            },
            {
                PermissionName: "discount",
                ModuleName: "Menu",
                Permissions: {
                    Read: true,
                    Create: true,
                    Update: true,
                    Delete: true
                }
            },
            {
                PermissionName: "programbuilder",
                ModuleName: "Menu",
                Permissions: {
                    Read: true,
                    Create: true,
                    Update: true,
                    Delete: true
                }
            },
            {
                PermissionName: "programs",
                ModuleName: "Menu",
                Permissions: {
                    Read: true,
                    Create: true,
                    Update: true,
                    Delete: true
                }
            },
            {
                PermissionName: "reportsurvey",
                ModuleName: "Menu",
                Permissions: {
                    Read: true,
                    Create: true,
                    Update: true,
                    Delete: true
                }
            },
            {
                PermissionName: "orgmembership",
                ModuleName: "Menu",
                Permissions: {
                    Read: true,
                    Create: true,
                    Update: true,
                    Delete: true
                }
            },
            {
                PermissionName: "membershipPaymentReport",
                ModuleName: "Menu",
                Permissions: {
                    Read: true,
                    Create: true,
                    Update: true,
                    Delete: true
                }
            },
            {
                PermissionName: "reservation",
                ModuleName: "Menu",
                Permissions: {
                    Read: true,
                    Create: true,
                    Update: true,
                    Delete: true
                }
            },
            {
                PermissionName: "reservationApproval",
                ModuleName: "Menu",
                Permissions: {
                    Read: true,
                    Create: true,
                    Update: true,
                    Delete: true
                }
            },
            {
                PermissionName: "reservationReport",
                ModuleName: "Menu",
                Permissions: {
                    Read: true,
                    Create: true,
                    Update: true,
                    Delete: true
                }
            },
            {
                PermissionName: "emailtorecruiters",
                ModuleName: "Menu",
                Permissions: {
                    Read: true,
                    Create: true,
                    Update: true,
                    Delete: true
                }
            }
        ];

        if (localStorage._Packages || !localStorage._LicenseType) {
            var allPackages = ["rentalreservation", "playermembership", "recruiting", "eventpayment"];
            var packages = "";
            if (!localStorage._LicenseType) {
                packages = allPackages;
            }
            else if (localStorage._Packages) {
                packages = localStorage._Packages.split(",");
            }
            for (var i = 0; i < allPackages.length; i++) {
                if (packages.indexOf(allPackages[i]) > -1) {
                    permissionJson.push({
                        PermissionName: allPackages[i],
                        ModuleName: allPackages[i],
                        Permissions: {
                            Read: true,
                            Create: true,
                            Update: true,
                            Delete: true
                        }
                    });
                }
            }
        }

        var defaultPermission = {
            Read: false,
            Create: false,
            Update: false,
            Delete: false
        };

        var checkPermission = function (name, access, config) {
            name = name || "";
            access = access || ["Read", "Create", "Update", "Delete"];
            config = config || {};

            var hasPermission = false;
            if (localStorage._LicenseType === "premium" || localStorage._LicenseType === "enterprise" || localStorage._LicenseType === "teamlicense" || !localStorage._LicenseType) {
                hasPermission = true;
                if (!config["AccessMenu"]) {
                    var permission = global.getMatchedPropertyByProperty(permissionJson, "PermissionName", name, "Permissions") || defaultPermission;
                    for (var i = 0; i < access.length; i++) {
                        hasPermission = hasPermission && permission[access[i]];
                    }
                }
            }
            else {
                if (config["AccessMenu"] === true) {
                    var restrict = global.getMatchedPropertyByProperty(coachMenuJson, "PermissionName", name);
                    if (restrict) {
                        hasPermission = false;
                    }
                    else {
                        hasPermission = true;
                    }
                }
                else {
                    hasPermission = false;
                }
            }
            return hasPermission;
        };

        return {
            hasPermission: checkPermission
        };
    }]);

    //Permission directive
    app.directive("permissionCheck", ['PermissionService', function (PermissionService) {
        return {
            restrict: "A",
            scope: {
                permissionname: "@permissionName",
                access: "@accessType"
            },
            replace: false,
            link: function (scope, elem, attrs) {
                scope.permissionname = scope.permissionname || "";
                scope.access = scope.access || "Read,Create,Update,Delete";
                if (PermissionService.hasPermission(scope.permissionname, scope.access.split(","))) {
                    elem.show();
                }
                else {
                    elem.hide();
                    //global.noLicenseDialog('show');
                }
            }
        };
    }]);

})();
