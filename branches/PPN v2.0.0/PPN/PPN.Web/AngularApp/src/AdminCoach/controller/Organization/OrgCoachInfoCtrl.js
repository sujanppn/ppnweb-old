

(function (module) {

    module.controller('OrgCoachInfoCtrl', ['$scope', 'API', '$timeout', 'dialogService', function ($scope, API, $timeout, dialogService) {

        window.document.title = "Organization Coach";

        //$scope._orgCoach = {};
        $scope.currentCoachId = 0;
        $scope._coachList = [];
        $scope._coachListForPrint = [];

        $scope._d = [];
        var _orgId = 0;
        var _userId = 0;

        $scope.verify = {};
        $scope._showTerminatedCoaches = false;
        $scope._notesHistoryList = [];
        $scope.dummyPhotoURL = baseURL + '/Content/assets/images/ppn/user.jpg';

        $scope._defaultOrgLogo = baseURL + '/Content/assets/images/ppn/logo-invert.png';
        $scope._orgLogo = apiBaseURL + localStorage['_OrgLogo'];
        if (localStorage['_OrgLogo'].length < 1) {
            $scope._orgLogo = $scope._defaultOrgLogo;
        }


        var loadLookUpList = function (isInit) {
            API.get('/organization/getorgcoachlookup').then(function (data) {
                if (data !== undefined && data !== null) {
                    $scope._d = data;
                    if (isInit) {
                        $scope._orgCoach.SportsId = $scope._d.SportsTypes[0].Id;
                        $scope._orgCoach.CoachTypeId = $scope._d.CoachTypes[0].Id;
                        $scope._orgCoach.PlayingCategoryId = $scope._d.PlayingCategorys[0].Id;
                        $scope._orgCoach.DivisionId = $scope._d.Divisions[0].Id;
                    }
                }
            });
        };

        $scope.getTooltipFormat = function (dataItem, field) {
            return global.getTooltipText(dataItem, field).Tooltip;
        }
        $scope.coachSearchText = '';
        $scope.orgCoachSearch = function () {


            //var grid = $("#memberTemplateGrid").data("kendoGrid");
            //grid.dataSource.page(1);

            try {
                $scope.orgCoachGrid.dataSource.page(1);
            } catch (ex) {
                console.log(ex);
            }
        };

        $scope.isOwnerToChangeOwnership = false;
        $scope.isOwnerToChangeDontSendEmail = false;

        $scope._orgCoachList = [];

        var getCoachList = function () {

            $scope.organizationCoachesGrid = {

                dataSource: {
                    schema: {
                        data: function (data) {
                            $scope._orgCoachList = data["OrganizationCoaches"];
                            return data["OrganizationCoaches"];
                        },
                        total: function (data) {
                            return data["pagination"].TotalRecords;
                        }
                    },
                    transport: {
                        read: function (e) {
                            var dir = "";
                            var field = "";
                            //var search = "";
                            if (e.data.sort !== undefined && e.data.sort[0] !== undefined) {
                                field = e.data.sort[0].field;
                                dir = e.data.sort[0].dir;
                            }
                            //if (e.data.filter !== undefined && e.data.filter !== undefined && e.data.filter !== null) {
                            //    search = e.data.filter.filters[0].value;
                            //}

                            var requestData = {
                                Page: e.data.page,
                                PageSize: e.data.pageSize,
                                FilterType: "",
                                Id: _orgId,
                                Direction: dir,
                                Field: field,
                                SearchText: $scope.coachSearchText,
                                showTerminatedCoaches: $scope._showTerminatedCoaches
                            };

                            API.getWithParams('/organization/GetOrganizationCoaches', requestData).then(function (data) {
                                if (data) {
                                    $scope._coachListForPrint = data["OrganizationCoaches"];
                                    e.success(data);
                                }
                                else {
                                    e.success({ OrganizationCoaches: [], pagination: { TotalRecords: 0 } });
                                }
                            });
                        }
                    },
                    serverPaging: true,
                    serverSorting: true,
                    serverFiltering: true
                },
                pageable: {
                    pageSize: 50,
                    pageSizes: [50, 100, 200, 500]
                },
                sortable: true,
                groupable: false,
                //filterable: {
                //    extra: false,
                //    operators: {
                //        string: {
                //            contains: "Contains",
                //            startswith: "Starts with"
                //        }
                //    }
                //},
                columns: [
                    {
                        headerTemplate: "<input type='checkbox' class='k-checkbox' id='chk_cAll' ng-click='selectAllUsers()' /><label class='k-checkbox-label' for='chk_cAll'></label>",
                        width: 1
                    },
                    { field: "", title: "", width: 25 },
                    { field: "FullName", title: "Name", width: 100 },
                    { field: "CoachTitle", title: "Title", width: 140 },
                    { field: "UserRoleName", title: "Role", width: 100 },
                    { field: "Gender", title: "Gender", width: 110 },
                    { field: "UserEmail", title: "Email", width: 60 },
                    { field: "PhoneNumber", title: "Phone", width: 220 },
                    { field: "UserStatusName", title: "Status", width: 120 },
                    { field: "ContractStatus", title: "Contract", width: 80 },
                    { field: "CoachStatus", title: "Available", width: 100 },
                    { field: "Notes", title: "Notes", width: 80 },
                    { field: "Action", title: "Actions", width: 60 },
                    { field: "", title: "", width: 90 },

                ],
                rowTemplate: kendo.template($("#orgCoach_RowTemplate").html())
            }
        };

        if (localStorage['_OrgId'] && localStorage['_OrgId'] !== '0') {
            _orgId = localStorage['_OrgId'];
            getCoachList();
        }

        if (localStorage['_UserId'] && localStorage['_UserId'] !== '0') {
            _userId = localStorage['_UserId'];
            getCoachList();
        }

        $scope.organizationCoachesSeasonTeamGrid = function (dataItem) {
            return {
                dataSource: {
                    schema: {
                        data: function (data) {
                            return data["CoachAssignedTeams"];
                        },
                        total: function (data) {
                            return data["pagination"].TotalRecords;
                        }
                    },
                    transport: {
                        read: function (e) {
                            var dir = "";
                            var field = "";
                            if (e.data.sort != undefined && e.data.sort[0] != undefined) {
                                field = e.data.sort[0].field;
                                dir = e.data.sort[0].dir;
                            }
                            var requestData = {
                                Page: e.data.page,
                                PageSize: e.data.pageSize,
                                FilterType: "",
                                Id: _orgId,
                                Direction: dir,
                                Field: field,
                                CoachId: dataItem.CoachId
                            };
                            API.getWithParams('/organization/GetCoachOrganizationTeams', requestData).then(function (data) {
                                if (data) {
                                    e.success(data);
                                }
                                else {
                                    e.success({ CoachAssignedTeams: [], pagination: { TotalRecords: 0 } });
                                }
                            });
                        }
                    },
                    serverPaging: true,
                    serverSorting: true,
                    serverFiltering: true,
                    pageSize: 20
                },
                scrollable: true,
                sortable: true,
                pageable: true,
                columns: [
                    { field: "", title: "Team Pic", width: 60 },
                    { field: "TeamName", title: "Team Name", width: 100 },
                    { field: "TeamGender", title: "Team Gender", width: 100 },
                    { field: "PlayingCategoryName", title: "Playing Category", width: 120 },
                    { field: "UserRoleDisplayName", title: "Role", width: "auto", width: 100 },
                    { field: "", title: "Team Color", width: 60 }
                ],
                rowTemplate: kendo.template($("#orgCoachTeam_RowTemplate").html())
            };
        }

        $scope._orgCoach = {
            OrganizationId: _orgId,
            CoachId: 0,
            CoachName: '',
            TitleIdList: [],
            UserRoleId: '',
            PlayingCategoryIdList: [],
            SpecialtyIdList: [],
            AvailableId: '',
            Notes: '',
            DontSendEmail: false

        };

        var GetAllOrgCoachField = function () {
            API.get('/OrganizationLookup/GetOrgCoachLookupJSON/' + _orgId + '/All').then(function (data) {

                $scope.AvailableList = data.AVAILABLESTATE;
                $scope.ContractStatusList = data.CONTRACTSTATUS;
                $scope.TitleList = data.COACHTITLE;
                $scope.PlayingCategoryList = data.PLAYINGCATEGORY;
                $scope.CoachSpecialityList = data.COACHSPECIALITY;
                $scope.CoachRolesList = data.ORGANIZATIONCOACHROLES;
            });
        };

        var checkTrueList = function () {

            //$scope._orgCoach.TitleIdList = [];
            $scope._orgCoach.PlayingCategoryIdList = [];
            $scope._orgCoach.SpecialtyIdList = [];

            //angular.forEach($scope.TitleList, function (data, key) {
            //    if (data.IsChecked === true) {
            //        $scope._orgCoach.TitleIdList.push(data.Id);
            //    }
            //});
            angular.forEach($scope.PlayingCategoryList, function (data, key) {
                if (data.IsChecked === true) {

                    $scope._orgCoach.PlayingCategoryIdList.push(data.Id);
                }
            });
            angular.forEach($scope.CoachSpecialityList, function (data, key) {
                if (data.IsChecked === true) {
                    $scope._orgCoach.SpecialtyIdList.push(data.Id);
                }
            });
        };

        //Title List
        var resetTitleMapping = function (item) {
            angular.forEach($scope.TitleList, function (val, key) {
                angular.forEach(item.CoachTitle, function (v, k) {
                    if (val.Id === v.CoachTitleId) {
                        $scope.TitleList[key].IsChecked = true;
                    }
                });
            });
        };
        //PlayingCategory List
        var resetPlayingCategoryMapping = function (item) {

            angular.forEach($scope.PlayingCategoryList, function (val, key) {
                angular.forEach(item.PlayingCategory, function (v, k) {
                    if (val.Id === v.PlayingCategoryId) {
                        $scope.PlayingCategoryList[key].IsChecked = true;
                    }
                });
            });
        };
        //CoachSpecility List
        var resetSpecialityMapping = function (item) {

            angular.forEach($scope.CoachSpecialityList, function (val, key) {
                angular.forEach(item.Speciality, function (v, k) {

                    if (val.Id === v.SpecialityId) {

                        $scope.CoachSpecialityList[key].IsChecked = true;
                    }
                });
            });
        };

        var getUserStatusLookup = function () {
            API.get('/CommonLookup/GetGeneralLookupJSON/USERSTATUS').then(function (data) {
                if (data['USERSTATUS']) {
                    $scope.userStatusLookup = data['USERSTATUS'];
                }
            });
        }
        getUserStatusLookup();

        $scope.editCoach = function (item) {


            //console.log(JSON.stringify(item));


            $scope.currentCoachId = 0;
            $scope.currentCoachId = item.UserId;
            $scope._orgCoach = {};
            API.get('/OrganizationLookup/GetOrgCoachLookupJSON/' + _orgId + '/All').then(function (data) {
                $scope.AvailableList = data.AVAILABLESTATE;
                $scope.TitleList = data.COACHTITLE;
                $scope.PlayingCategoryList = data.PLAYINGCATEGORY;
                $scope.CoachSpecialityList = data.COACHSPECIALITY;
                $scope.CoachRolesList = data.ORGANIZATIONCOACHROLES;
                $scope.ContractStatusList = data.CONTRACTSTATUS;
                resetSpecialityMapping(item);
                resetPlayingCategoryMapping(item);
                //resetTitleMapping(item);
            });
            angular.copy(item, $scope._orgCoach);

            var roleList = JSON.parse(localStorage['_Roles'])['ROLELIST'];
            var curOrg = global.getMatchedPropertyByProperty(roleList, 'OrganizationId', _orgId, null);
            var isSelf = false;
            if (curOrg && curOrg["CoachId"] == item["CoachId"] ) {
                isSelf = true;
            }
            $scope.isOwnerToChangeOwnership = (curOrg && curOrg["IsOrganizationOwner"] && !isSelf && item["UserRoleName"] == "Administrator");
            $scope.isOwnerToChangeDontSendEmail = (curOrg && curOrg["IsOrganizationOwner"] && !isSelf);

            //console.log($scope.isOwnerToChangeOwnership);
            global.slideModalShow('#EditCoachOrgInfoSlider', '.page-header', 'M');
            //console.log(item);
        };

        $scope.EditCoachOrgInfoSliderCloseBtn = function () {
            global.slideModalShow('#EditCoachOrgInfoSlider', '.page-header', 'M');
            $('#EditCoachOrgInfoSlider.popupSlide').attr('size', '');
        }

        $scope.EditCoachOrgInfoSliderCompExp = function () {
            global.slideModalMinMax('#EditCoachOrgInfoSlider', '.page-header', 'M');

        }
        var setRole = function (roleList) {
            var orgRoleName = global.getMatchedPropertyByProperty(roleList, 'OrganizationId', _orgId, 'RoleName');
            $.get(baseURL + '/User/SetOrgRole/' + orgRoleName).success(function (data) {
                setTimeout(function () {
                    location.reload();
                }, 500);
            });
        };
        var getCurrentUserRoles = function () {
            API.get('/organization/GetCurrentUserRoles').then(function (data) {
                if (data.Data && data.Data['ROLELIST']) {
                    localStorage['_Roles'] = JSON.stringify(data.Data);
                    setRole(data.Data['ROLELIST']);
                }
            });
        };

        var orgCoachUpdate = function () {
            if (!$scope._orgCoach.DontSendEmail) {
                $scope._orgCoach.DontSendEmail = false;
            }
            var isValidModel = true;
            checkTrueList();
            if (isValidModel) {
                API.post('/Organization/OrganizationCoachUpdate', JSON.stringify($scope._orgCoach)).then(function (data) {
                    //return;
                    //console.log($scope.currentCoachId && _userId == $scope.currentCoachId);
                    if ($scope.currentCoachId && _userId == $scope.currentCoachId) {
                        getCurrentUserRoles();
                    }
                    try {
                        $scope.orgCoachGrid.dataSource.read();
                    } catch (ex) {
                        //console.log(ex);

                    }
                    getCurrentUserRoles();
                    //  $("#coachOrgModalLabel").modal('hide');
                    global.slideModalShow('#EditCoachOrgInfoSlider', '.page-header', 'S');
                    $('#EditCoachOrgInfoSlider.popupSlide').attr('size', '');
                });
            }
        };
        $scope.orgId = _orgId;

        var setOwner = function () {
            //var model = $scope._orgCoach //required parms only;
            var saveToObj = {
                OrganizationId: _orgId,
                AssignedOwnerUserId: $scope._orgCoach.UserId,
            };

            API.post('/Organization/UpdateOrgCoachOwner', saveToObj).then(function (data) {
                getCurrentUserRoles();
                //orgCoachUpdate();
            });
        };

        $scope._verifyPassword = function () {
            var isValid = true;
            if (isValid) {
                API.post('/Settings/GetUserQuestions', "'" + $scope.verify.Password + "'", { ShowSuccessMessage: false }).then(function (data) {
                    setOwner();
                    $('#verify-password-editCoach').modal('hide');
                });
            }
        };

        $scope.saveOrcCoach = function () {
            $scope.verify = {};
            if ($scope._orgCoach.IsOwner) {
                $('#verify-password-editCoach').modal('show');
            } else {
                orgCoachUpdate();
            }
        };

        $scope._viewNotes = function (coachId) {
            API.get('/organization/GetCoachNotes/' + coachId).then(function (data) {
                //console.log('notesss');
                //console.log(data);
                $scope._notesHistoryList = data['Notes'];
                $('#NotesHistoryModal').modal('show');
                global.slideModalShow('#NoteHistoryListSlider', '.page-header', 'S');

            });
        }
        $scope.NoteHistoryListSliderCloseBtn = function () {
            global.slideModalShow('#NoteHistoryListSlider', '.page-header', 'S');
            $('#NoteHistoryListSlider.popupSlide').attr('size', '');
        }

        $scope.NoteHistoryListSliderCompExp = function () {
            global.slideModalMinMax('#NoteHistoryListSlider', '.page-header', 'S');

        }

        $scope._getCoachInfoForContract = function (data) {
            if (data) {
                $scope.$broadcast('openPlayerContract', data);
            }
        };

        $scope.$on('reloadGridAfterContractUpdate', function (event) {
            try { $scope.grid.dataSource.read(); } catch (ex) { }
        });

        //Copy coach to another org
        $scope.adminOrgList = [];
        $scope._selectedAdminOrgId = 0;
        $scope.selectedUsersShowInSlider = [];

        var getSelectedUsers = function () {
            var len = $scope._orgCoachList.length;
            $scope.selectedUsersShowInSlider = [];
            for (var i = 0; i < len; i++) {
                if ($('#chk_c' + $scope._orgCoachList[i].UserId).prop('checked')) {
                    $scope.selectedUsersShowInSlider.push($scope._orgCoachList[i]);
                }
            }
        };

        $scope.selectAllUsers = function () {
            var len = $scope._orgCoachList.length;
            if ($('#chk_cAll').prop('checked')) {
                for (var i = 0; i < len; i++) {
                    if ($scope._orgCoachList[i].UserStatus !== 'Released') {
                        $('#chk_c' + $scope._orgCoachList[i].UserId).prop('checked', true);
                    }
                }
            }
            else {
                for (var i = 0; i < len; i++) {
                    $('#chk_c' + $scope._orgCoachList[i].UserId).prop('checked', false);
                    $('#chk_c' + $scope._orgCoachList[i].UserId).removeAttr('checked');
                }
            }
        }

        $scope.openCopyOrgCoachSlider = function () {
            API.get('/organization/AdminCoachOrganizationGet/' + _orgId).then(function (data) {
                if (data && data.Data) {
                    $scope.adminOrgList = data.Data;
                    if (data.Data.length) {
                        $scope._selectedAdminOrgId = $scope.adminOrgList[0].Id;
                        getSelectedUsers();
                        global.slideModalShow('#copyCoachToAnotherOrgSlider', '.page-header', 'S');
                    }
                }
            });
        };

        $scope.copyCoachToAnotherOrg = function () {

            dialogService.showDialog("Confirmation", "Are you sure you want to copy these coaches?").then(function (res) {
                var len = $scope.selectedUsersShowInSlider.length;
                if (len < 1) {
                    return;
                }
                var selectedUserIds = [];
                for (var i = 0; i < len; i++) {
                    if ($('#chk_c' + $scope.selectedUsersShowInSlider[i].UserId).prop('checked') === true) {
                        selectedUserIds.push($scope.selectedUsersShowInSlider[i].UserId);
                    }
                }
                var obj = {
                    FromOrgId: _orgId,
                    ToOrgId: $scope._selectedAdminOrgId,
                    UserIds: selectedUserIds
                };
                API.post("/organization/MoveOrganizationCoach", obj).then(function (data) {
                    $('#chk_cAll').prop('checked', false);
                    $('#chk_cAll').removeAttr('checked');
                    $scope.selectAllUsers();
                    $scope.selectedUsersShowInSlider = [];
                    global.slideModalShow('#copyCoachToAnotherOrgSlider', '.page-header', 'S');
                    $('#copyCoachToAnotherOrgSlider.popupSlide').attr('size', '');
                });
            });
        };
        $scope._getIsOwnerValue = function () {
            $scope.verify.Password = "";
            $('#verify-password-editCoach').modal('show');

        };


        $scope.onAdminOrgChange = function (orgId) {
            $scope._selectedAdminOrgId = orgId;
        };

        $scope.copyCoachToAnotherOrgSliderCloseBtn = function () {
            global.slideModalShow('#copyCoachToAnotherOrgSlider', '.page-header', 'S');
            $('#copyCoachToAnotherOrgSlider.popupSlide').attr('size', '');
        };
        $scope.copyCoachToAnotherOrgSliderCompExp = function () {
            global.slideModalMinMax('#copyCoachToAnotherOrgSlider', '.page-header', 'S');
        };

        //Print coaches
        $scope._organizationName = '';
        $scope._cityName = '';

        var roleList = JSON.parse(localStorage._Roles).ROLELIST;
        var currentOrg = angular.copy(global.getMatchedPropertyByProperty(roleList, 'OrganizationId', _orgId, null));

        if (currentOrg) {
            $scope._organizationName = currentOrg.OrganizationName;
            $scope._cityName = currentOrg.City;
        }

        $scope.printCoachesListTable = function () {

            if ($scope._coachListForPrint.length > 0) {
                setTimeout(function () {
                    PrintDiv();
                }, 300);
            } else {
                alert("No coaches fount");
                return;
            }
            
        };

        function PrintDiv() {
            var divToPrint = document.getElementById('printEventList');
            var popupWin = window.open('', '_blank');
            popupWin.document.open();
            popupWin.document.write('<html> <head><style>table{font-family: Roboto, "Helvetica Neue", Helvetica, Arial, sans-serif;}table, th, td {border: 1px solid #e3e3e3;border-collapse: collapse;color: #4a4a4a;}th, td {padding: 5px;}th {text-align: left;} .activity-log-footer {position: absolute;bottom: 0; width: 100%;visibility:hidden;}table tr:nth-child(even){background:#f7f7f7;}</style></head><body onload="window.print()"> ' + divToPrint.innerHTML + '   </html>');
            popupWin.document.close();
        }

    }]);

})(angular.module('AdminCoachModuleSPA'));