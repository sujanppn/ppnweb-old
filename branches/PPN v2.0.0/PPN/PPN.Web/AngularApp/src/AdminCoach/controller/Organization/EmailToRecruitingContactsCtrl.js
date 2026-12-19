(function (module) {


    module.controller('EmailContactsCtrl', ['$scope', 'API', '$location', '$timeout', 'CommonLookupService', 'SchedulerService', 'dialogService', '$timeout',
        function ($scope, API, $location, $timeout, CommonLookupService, SchedulerService, dialogService, $timeout) {

            window.document.title = "Email Sender";

            var userType = localStorage['_UserType'];
            $scope.isOrgAdmin = false;
            var _orgId = 0;
            var _sportsID = 0;
            var _seasonId = 0;
            if (localStorage._OrgId && localStorage["_OrgId"] !== '0') {
                _orgId = localStorage._OrgId;
                $scope.isOrgAdmin = global.getMatchedPropertyByProperty(JSON.parse(localStorage._Roles).ROLELIST, 'OrganizationId', _orgId, 'RoleName') === 'Org_Admin';
            }

            if (localStorage._OrgSportsId && localStorage._OrgSportsId !== '0') {
                _sportsID = localStorage._OrgSportsId;
            }

            if (localStorage._OrgSeasonId && localStorage._OrgSeasonId !== '0') {
                _seasonId = localStorage._OrgSeasonId;
            }

            if (localStorage._UserType == 'Coach') {
                $scope.isCoach = true;
            }
            var date = new Date();
            var currentDate = (date.getMonth() + 1) + '/' + date.getDate() + '/' + date.getFullYear();

            var d = new Date(); // today!
            var x = 30; // go back 30 days!
            d.setDate(d.getDate() - x);

            var startdate = (d.getMonth() + 1) + '/' + d.getDate() + '/' + d.getFullYear();

            $scope.FilterModelEvent = {
                SearchText: '',
                StartDate: startdate,
                EndDate: currentDate
            };

            var timeZoneIdentifier = global.userTimezoneOffset;

            //Check if HH is enabled for any org
            $scope._showHitterHandicapForRecruiting = false;
            if (localStorage._ShowHitterHandicap == 'true') {
                $scope._showHitterHandicapForRecruiting = true;
            }


            $scope._sentEmails = [];
            $scope._newEmail = {};
            $scope._emailDetail = {};
            $scope.deleteSentIds = [];
            $scope._showDetailFlag = false;
            $scope.tempEmailState = '';

            $scope.pagination = {
                PageNumber: 1,
                PageSize: 10,
                TotalRecords: 0,
                TotalPages: 0
            };

            $scope.filter = {
                OrganizationId: _orgId,
                FromDate: moment().subtract(30, "days").format("MM/DD/YYYY"),
                ToDate: moment().format("MM/DD/YYYY"),
                TimeZoneIdentifier: global.userTimezoneOffset,
                EventTypeLookUpName: "",
                EventMetaId: "",
                IsSurvey: false,
                NumOfRow: 10,
                SelectedActivity: []
            };

            $scope.kendoEditorTools = [
                'formatting',
                'bold',
                'italic',
                'underline',
                'justifyleft',
                'justifyCenter',
                'justifyRight',
                'justifyFull',
                'insertUnorderedList',
                'insertOrderedList',
                'indent',
                'outdent',
                'insertHyperlink',
                'insertImage',
                'createTable',
                'foreColor',
                'backColor',

            ];

            // if (localStorageService.getMyLicenseType !== 'coachbasic') {
            $scope.kendoEditorTools.push({
                name: 'MessageTemplate',
                //tooltip: 'Message Template',
                //exec: function (e) {
                //    $scope.openMsgSnippetListSlider();
                //},
                template: '<span style="float:right;" id="templateIdMsg"><i class="fa fa-file-text-o fs-16 margin-15 snippet-icon" aria-hidden="true" ng-click="openMsgSnippetListSlider()" title="Insert message template"></i></span>'
            });
            //}
            var getMsgSnippetList = function () {
                API.get("/Organization/GetMessageSnippetList/" + _orgId, { ShowLoader: true }).then(function (data) {
                    if (data.Data) {
                        $scope._msgSnippetList = data.Data;
                    } else {
                        $scope._msgSnippetList = [];
                    }
                });
            }


            //Msg snippet
            $scope.msgSnippet = {};
            $scope._msgSnippetList = [];
            var initMsgSnippet = function (snippet) {
                if (snippet) {
                    $scope.msgSnippet = {
                        SnippetId: snippet.SnippetId,
                        Title: snippet.Title,
                        Subject: snippet.Subject,
                        Body: snippet.Body,
                        OrganizationId: snippet.OrganizationId
                    };
                }
                else {
                    $scope.msgSnippet = {
                        SnippetId: "",
                        Title: "",
                        Subject: "",
                        Body: "",
                        OrganizationId: _orgId
                    };
                }
            }

            var getMsgSnippetList = function () {
                API.get("/Organization/GetMessageSnippetList/" + _orgId, { ShowLoader: true }).then(function (data) {
                    if (data.Data) {
                        $scope._msgSnippetList = data.Data;
                    } else {
                        $scope._msgSnippetList = [];
                    }
                });
            }

            $scope.openAddMsgSnippetSlider = function (snippet) {
                initMsgSnippet(snippet);
                global.slideModalShow("#addMsgSnippetSlider", ".page-header", "M");
            }



            $scope.openMsgSnippetListSlider = function () {
                getMsgSnippetList();
                global.slideModalShow("#msgSnippetListSlider", ".page-header", "M");
            }

            $scope.useThisSnippet = function (snippet) {
                $scope._newEmail.Subject = snippet.Subject ? snippet.Subject : "";
                $scope._newEmail.Text = snippet.Body ? snippet.Body : "";

                ///$rootScope.sliderClose('#msgSnippetListSlider', 'M');

                global.slideModalShow("#msgSnippetListSlider", ".page-header", "M");
            }

            $scope._deleteMsgSnippet = function (snippetId) {
                dialogService.showDialog("Delete Confirmation", "Do you want to delete this template?").then(function (res) {
                    API.delete("/Organization/DeleteMessageSnippet/" + snippetId + "/" + _orgId).then(function (data) {
                        getMsgSnippetList();
                        //$rootScope.sliderClose('#msgSnippetListSlider', 'M');
                    });
                });
            }


            $scope._saveMsgSnippet = function () {
                var model = {
                    SnippetId: $scope.msgSnippet.SnippetId || 0,
                    Title: $scope.msgSnippet.Title,
                    Subject: $scope.msgSnippet.Subject,
                    Body: $scope.msgSnippet.Body,
                    OrganizationId: $scope.msgSnippet.OrganizationId
                };
                API.post("/Organization/SaveMessageSnippet", JSON.stringify(model)).then(function (data) {
                    //refresh snippet list
                    getMsgSnippetList();
                    global.slideModalShow("#addMsgSnippetSlider", ".page-header", "S");

                });
            }


            $scope.tab = 'compose';
            $scope.adhocVisible = false;
            $scope.myFullName = localStorage['_FirstName'] + " " + localStorage['_LastName'];

            var resetCheckAllBoxes = function () {
                $scope.deleteSentIds = [];
                $('input.msg:checkbox').prop('checked', false);
            }

            resetCheckAllBoxes();
            $scope.filterByContractStatus = false;

            var getSentEmails = function () {
                var buildUrl = '/Message/RecruitingEmail?OrganizationId=' + _orgId +
                    '&PageNumber=' + $scope.pagination['PageNumber'] +
                    '&PageSize=' + $scope.pagination['PageSize'] +
                    '&TimeZoneIdentifier=' + timeZoneIdentifier;
                API.get(buildUrl).then(function (data) {
                    //console.log(data);
                    if (data && data.Data) {
                        $scope._sentEmails = data.Data['RecruitingEmails'];
                        $scope.pagination = data.Data['Pagination'];
                    }
                });
            };

            $scope.resetNewEmail = function () {
                $scope._newEmail = {
                    Members: [],
                    Subject: '',
                    Text: ''
                };
            };

            $scope._getEmailDetail = function (id) {
                API.get('/Message/RecruitingEmailDetail/' + id + '/' + timeZoneIdentifier, { ShowLoader: true }).then(function (data) {
                    //console.log(data);
                    if (data && data.Data) {
                        $scope._emailDetail = data.Data;
                        $scope._showDetailFlag = true;
                    }
                });
            };

            $scope._handleSentMsgCheck = function (guid, index) {
                if (guid === 'all') {
                    if ($('#chkSentAll').is(":checked")) {
                        $scope.deleteSentIds = [];
                        for (var i = 0; i < $scope._sentEmails.length; i++) {
                            $('#chkSent_' + i).prop('checked', $('#chkSentAll').is(":checked"));
                            $scope.deleteSentIds.push($scope._sentEmails[i].GUID);
                        }
                    }
                    else {
                        for (var i = 0; i < $scope._sentEmails.length; i++) {
                            $('#chkSent_' + i).prop('checked', $('#chkSentAll').is(":checked"));
                            $scope.deleteSentIds = [];
                        }
                    }
                }
                else {
                    if ($('#chkSent_' + index).is(":checked")) {
                        $scope.deleteSentIds.push(guid);
                    }
                    else {
                        $scope.deleteSentIds.splice($.inArray(guid, $scope.deleteSentIds), 1);
                    }
                }
            };

            $scope.nextPage = function () {
                if ($scope.pagination['PageNumber'] < $scope.pagination['TotalPages']) {
                    $scope.pagination['PageNumber'] = $scope.pagination['PageNumber'] + 1;
                    getSentEmails();
                }
            };

            $scope.previousPage = function () {
                if ($scope.pagination['PageNumber'] > 1) {
                    $scope.pagination['PageNumber'] = $scope.pagination['PageNumber'] - 1;
                    getSentEmails();
                }
            };

            function divExpand(id) {
                var id = id;
                if ($(id).find('.added-invities-section').height() > 170) {
                    $(id).find('.added-invities-section-toggle').css({ 'display': 'block' });
                    $(id).find('.added-invities-section-toggle > i.fa').addClass('fa-chevron-circle-up');
                }
                else {
                    $(id).find('.added-invities-section-toggle').css({ 'display': 'none' });
                    $(id).find('.added-invities-section-toggle > i.fa').addClass('fa-chevron-circle-down');
                }
                // console.log($(id).find('.added-invities-section').height());

                $(id).find('.added-invities-section-toggle').on('click', function () {
                    var addedInvitiesSectionHeight = $(id).find('.added-invities-section').height();
                    if ($(this).find('i.fa').hasClass('fa-chevron-circle-down')) {
                        $(id).find('.added-invities-wrapper').css({ 'height': addedInvitiesSectionHeight + 15 });
                        $(id).find('.added-invities-section-toggle > i.fa').removeClass('fa-chevron-circle-down').addClass('fa-chevron-circle-up');
                    }
                    else {
                        $(id).find('.added-invities-wrapper').css({ 'height': 170 });
                        $(id).find('.added-invities-section-toggle > i.fa').removeClass('fa-chevron-circle-up').addClass('fa-chevron-circle-down');
                    }
                });
                //console.log(id);
            };


            //Ad-hoc for coach
            $scope.contractStatusByName = '';

            if (userType === 'Coach') {
                $scope.adhocVisible = true;
                $scope.contractStatusList = [];
                $scope.adhocPlayerList = [];
                $scope.contractStatusId = 0;

                $scope.selectedAdhocUserIds = [];
                var oldSelectedAdhocUserIds = [];

                $scope.gradYearLookup = CommonLookupService.gradYearLookupForMessage();
                SchedulerService.getAgeLevelDataSource($scope);

                var getContractStatusList = function () {
                    API.get('/Scheduler/GetContractStatus/evaluation').then(function (data) {
                        $scope.contractStatusList = data;
                        $scope.contractStatusId = global.getMatchedPropertyByProperty($scope.contractStatusList, 'Value', 'Offer', 'Id');
                    });
                };

                $scope.getAdhocPlayerList = function (contractStatusId) {
                    $scope.contractStatusId = contractStatusId;
                };

                getContractStatusList();

                $scope.openAdhocModal = function () {
                    oldSelectedAdhocUserIds = $scope.selectedAdhocUserIds;
                    var idx = -1;
                    angular.forEach($scope.adhocPlayerList, function (obj, key) {
                        idx = $.inArray(obj.UserId + ":I", $scope._newEmail.Members);

                        if (idx > -1) {
                            $('#chkAdhocPlayer_' + key).prop('checked', true);
                        }
                        else {
                            $('#chkAdhocPlayer_' + key).prop('checked', false);
                        }
                    });

                    //$('#filterByContractStatusChkbox').prop('checked', true);
                    $('#adHocModal').modal('show');
                };

                $scope._handleContractStatusCheck = function (userId, index) {
                    if (userId === 'all') {
                        if ($('#chkContractStatusAll').is(":checked")) {
                            $scope.selectedAdhocUserIds = [];
                            for (var i = 0; i < $scope.adhocPlayerList.length; i++) {
                                $('#chkAdhocPlayer_' + i).prop('checked', $('#chkContractStatusAll').is(":checked"));
                                $scope.selectedAdhocUserIds.push($scope.adhocPlayerList[i].UserId);
                            }
                        }
                        else {
                            for (var i = 0; i < $scope.adhocPlayerList.length; i++) {
                                $('#chkAdhocPlayer_' + i).prop('checked', $('#chkContractStatusAll').is(":checked"));
                                $scope.selectedAdhocUserIds = [];
                            }
                        }
                    }
                    else {
                        if ($('#chkAdhocPlayer_' + index).is(":checked")) {
                            $scope.selectedAdhocUserIds.push(userId);
                        }
                        else {
                            $scope.selectedAdhocUserIds.splice($.inArray(userId, $scope.selectedAdhocUserIds), 1);
                        }
                    }
                };

                var resetAdhocCheckboxes = function () {
                    $('#chkContractStatusAll').prop("checked", false);
                    $scope._handleContractStatusCheck('all', -1);
                    $scope.selectedAdhocUserIds = [];
                };

                $scope.includeAdhocPlayers = function () {
                    if (!$scope.filterByContractStatus) {
                        $('#adHocModal').modal('hide');
                        return;
                    };

                    var idx = -1;
                    angular.forEach($scope.adhocPlayerList, function (obj, key) {
                        idx = $.inArray(obj.UserId + ":I", $scope._newEmail.Members);

                        if ($('#chkAdhocPlayer_' + key).is(":checked")) {
                            if (idx < 0) {
                                $scope._newEmail.Members.push(obj.UserId + ":I");
                            }
                        }
                        else if (idx > -1) {
                            $scope._newEmail.Members.splice(idx, 1);
                        }
                    });

                    $('#adHocModal').modal('hide');
                }

                $scope.excludeAdhocPlayers = function () {
                    $scope.selectedAdhocUserIds = oldSelectedAdhocUserIds;
                    $('#adHocModal').modal('hide');
                };

                $('#adHocModal').on('hiden.bs.modal', function () {
                    var scope = angular.element($("#messageContent")).scope();
                    scope.excludeAdhocPlayers();
                    scope.$apply();
                });
            }

            ////add Member List by Template
            var clearFunction = function () {
                $scope.memberFilter = {
                    Name: '',
                    Type: '',
                    GradYears: [],
                    AgeGroupIds: [],//($scope.ageLevelList && $scope.ageLevelList.length > 0) ? $scope.ageLevelList[0].Id : [],
                    CurrentSeasonOnly: true,
                    DobStart: '',
                    DobEnd: '',
                    contractStatusByName: ''
                };
                $('#graduationYearId').val('');
                $('#playerAndTeamNameId').val('');
                $('#chk_mAll').prop('checked', false);
                $('#chk_mAll').removeAttr('checked');
            };
            clearFunction();

            $scope.positionList = [];
            $scope.memberListPush = [];
            $scope.memberList = [];
            $scope.orginalMemberNameList = [];
            var memberCount = 0;
            var isSaveMember = false;

            $scope.isDateOfBirth = false;




            setTimeout(function () {

                $scope.member_kOptions = {
                    dataSource: {
                        schema: {
                            data: function (data) {
                                if (data["TeamAndIndividuals"]) {
                                    $scope.memberList = [];
                                    var checkListCount = 0;
                                    var dataList = data["TeamAndIndividuals"];
                                    angular.forEach($scope.memberListPush, function (obj, key) {
                                        angular.forEach(dataList, function (dObj, key) {
                                            if (obj.Id === dObj.Id) {
                                                dObj.IsChecked = true;
                                                checkListCount = checkListCount + 1;
                                            }
                                        });
                                    });

                                    if (dataList.length === checkListCount) {
                                        $('#chk_mAll').prop('checked', true);
                                    }
                                    else {
                                        $('#chk_mAll').prop('checked', false);
                                    }
                                    $scope.memberList = dataList;
                                    return data["TeamAndIndividuals"] || [];


                                } else {
                                    $scope.memberList = [];
                                    checkListCount = 0;
                                    dataList = data["AdhocPlayers"];
                                    angular.forEach($scope.memberListPush, function (obj, key) {
                                        angular.forEach(dataList, function (dObj, key) {
                                            if (obj.Id === dObj.Id) {
                                                dObj.IsChecked = true;
                                                checkListCount = checkListCount + 1;
                                            }
                                        });
                                    });

                                    if (dataList.length === checkListCount) {
                                        $('#chk_mAll').prop('checked', true);
                                    }
                                    else {
                                        $('#chk_mAll').prop('checked', false);
                                    }
                                    $scope.memberList = dataList;
                                    return data["AdhocPlayers"] || [];
                                }

                            },
                            total: function (data) {
                                return data["Pagination"].TotalRecords || 0;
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
                                var filterOptions = {};

                                if ($scope.isDateOfBirth) {
                                    filterOptions = {
                                        OrgId: _orgId,
                                        Page: e.data.page,
                                        PageSize: e.data.pageSize,
                                        Dir: dir,
                                        Field: field,
                                        SeasonId: _seasonId,
                                        BirthDateFrom: $scope.memberFilter.DobStart ? $scope.memberFilter.DobStart : '',
                                        BirthDateTo: $scope.memberFilter.DobEnd ? $scope.memberFilter.DobEnd : '',
                                        FromCurrentSeasonOnly: $scope.memberFilter.CurrentSeasonOnly
                                    };
                                }
                                else {
                                    filterOptions = {
                                        OrgId: _orgId,
                                        Page: e.data.page,
                                        PageSize: e.data.pageSize,
                                        Dir: dir,
                                        Field: field,
                                        SeasonId: _seasonId,
                                        SearchText: $scope.memberFilter.Name ? $scope.memberFilter.Name : '',
                                        AgeGroupIdArray: $scope.memberFilter.AgeGroupIds ? $scope.memberFilter.AgeGroupIds.toString() : '',
                                        GraduationYearArray: $scope.memberFilter.GradYears ? $scope.memberFilter.GradYears.toString() : '',
                                        Type: $scope.memberFilter.Type ? $scope.memberFilter.Type : 'T,G,P',
                                        FromCurrentSeasonOnly: $scope.memberFilter.CurrentSeasonOnly
                                        //PositionArray: $scope.memberFilter.positionIds ? $scope.memberFilter.positionIds.toString() : ''
                                    };
                                    $scope.isCheckedSrch = false;
                                }

                                if ($scope.filterByContractStatus) {

                                    var filterOptionsByContractStauts = {
                                        ContractStatusId: $scope.contractStatusId,
                                        OrgId: _orgId,
                                        SearchText: $scope.memberFilter.contractStatusByName
                                    };

                                    API.getWithParams('/Message/GetPlayersByFiltering', filterOptionsByContractStauts).then(function (data) {

                                        if (data !== undefined && data !== null) {

                                            angular.forEach(data["Data"].AdhocPlayers, function (item, index) {
                                                try {
                                                    item.UserId = item.Id.slice(0, item.Id.indexOf(':'));
                                                } catch (e) {
                                                    console.log(e);
                                                }

                                            });
                                            e.success(data["Data"]);
                                        }
                                        else {
                                            e.success({ "Pagination": { TotalRecords: 0 }, "AdhocPlayers": [] });
                                        }

                                    }, function (err) {
                                        console.log(err);
                                        e.success({ "Pagination": { TotalRecords: 0 }, "AdhocPlayers": [] });
                                    });

                                } else {

                                    API.getWithParams('/Message/GetTeamAndIndividualWithFilter', filterOptions).then(function (data) {

                                        if (data !== undefined && data !== null) {

                                            angular.forEach(data["Data"].TeamAndIndividuals, function (item, index) {
                                                try {
                                                    item.UserId = item.Id.slice(0, item.Id.indexOf(':'));
                                                } catch (e) {
                                                    console.log(e);
                                                }

                                            });

                                            e.success(data["Data"]);
                                        }
                                        else {
                                            e.success({ "Pagination": { TotalRecords: 0 }, "AdhocPlayers": [] });
                                        }

                                    }, function (err) {
                                        console.log(err);
                                        e.success({ "Pagination": { TotalRecords: 0 }, "AdhocPlayers": [] });
                                    });

                                }
                            }
                        },
                        pageSize: 50,
                        serverPaging: true,
                        serverSorting: true
                    },
                    rowTemplate: kendo.template($("#memberListTemplate").html()),
                    sortable: true,
                    pageable: {
                        pageSize: 50,
                        pageSizes: [20, 50, 100],
                        refresh: true,
                        messages: {
                            itemsPerPage: ""
                        }
                    },
                    columns: [
                        {
                            headerTemplate: "<input type='checkbox' class='k-checkbox' id='chk_mAll' ng-click='selectAllMember()'/><label class='k-checkbox-label'for='chk_mAll'></label> ",
                            width: "5%"
                        },
                        {
                            title: "Name",
                            field: "FullName",
                            width: "45%"
                        }, {
                            title: "Date Of Birth",
                            field: "DateOfBirth",
                            width: "20%"
                        },
                        {
                            title: "Status",
                            field: "StatusName",
                            width: "10%"
                        },
                        {
                            title: "Graduation Year",
                            field: "GraduationYear",
                            width: "15%"
                        },

                        {
                            title: "Type",
                            field: "UserType",
                            width: "10%"
                        }
                    ]
                };

            }, 1000);


            //setTimeout(function () {
            //    $scope.eventList_kOptions = {
            //        dataSource: {
            //            schema: {
            //                data: function (data) {
            //                    return data["EventList"];
            //                },
            //                total: function (data) {

            //                    try {
            //                        return data["Pagination"].TotalRecords;
            //                    } catch (e) {
            //                        console.log(e);
            //                        return 0;
            //                    }

            //                }
            //            },
            //            transport: {
            //                read: function (e) {
            //                    var dir = "asc";
            //                    var field = "EventName";
            //                    if (e.data.sort != undefined && e.data.sort[0] != undefined) {
            //                        field = e.data.sort[0].field;
            //                        dir = e.data.sort[0].dir;
            //                    }

            //                    var filterOptionsEvent = {
            //                        OrganizationId: _orgId,
            //                        PageNumber: e.data.page,
            //                        PageSize: e.data.pageSize,
            //                        Dir: dir,
            //                        Field: field,
            //                        SeasonId: _seasonId,
            //                        EventTypeLookUpName: '',
            //                        SearchText: $scope.FilterModelEvent.SearchText,
            //                        FromDate: $scope.FilterModelEvent.StartDate,
            //                        ToDate: $scope.FilterModelEvent.EndDate,
            //                        IsRecruting: true,
            //                        ShowAll: 0,
            //                    };

            //                    API.getWithParams('/report/EventListByFilter', filterOptionsEvent, { ShowLoader: true }).then(function (data) {
            //                        data = data.Data;
            //                        $scope.eventList = data["EventList"];
            //                        if (data !== undefined && data !== null) {
            //                            e.success(data);
            //                        }
            //                        else {
            //                            e.success({ "Pagination": { TotalRecords: 0 }, "EventList": [] });
            //                        }
            //                    }, function (err) {
            //                        e.success({ "Pagination": { TotalRecords: 0 }, "EventList": [] });
            //                    });

            //                }
            //            },
            //            pageSize: 50,
            //            serverPaging: true,
            //            serverSorting: true
            //        },
            //        pageable: {
            //            pageSize: 50,
            //            pageSizes: [20, 50, 100],
            //            refresh: true,
            //            messages: {
            //                itemsPerPage: ""
            //            }
            //        },
            //        sortable: true,
            //        groupable: false,
            //        pageSize: 20,
            //        columns: [
            //            {
            //                headerTemplate: "<input type='checkbox' class='k-checkbox' id='chk_EAll' ng-click='selectAllEvent()'/><label class='k-checkbox-label'for='chk_EAll'></label> ",
            //                width: 20
            //            },
            //            { field: "EventName", title: "Title", width: 200 },
            //            { field: "StartDate", title: "Start Date", width: 200 }
            //        ],
            //        rowTemplate: kendo.template($("#eventListTemplateId").html())
            //    };
            //}, 2000);



            var getPositionList = function () {
                API.get("/SportsType/GetSportPositions/" + _sportsID).then(function (data) {
                    $scope.positionList = data;
                });
            };
            getPositionList();

            $scope.searchByContractStatus = function () {
                try {
                    $("#memberTemplateGrid").data("kendoGrid").dataSource.read();
                } catch (e) {
                    console.log(e);
                }
            };

            $scope.filterByEvent = function () {

                try {
                    $("#memberTemplateEventGrid").data("kendoGrid").dataSource.read();
                }
                catch (e) {
                    console.log(e);
                }

            };


            $scope.getfilterByContractStatusModl = function (filterByContractStatus) {

                if (filterByContractStatus) {
                    $scope.filterByContractStatus = filterByContractStatus;
                    try {
                        $("#memberTemplateGrid").data("kendoGrid").dataSource.read();
                    }
                    catch (e) {
                        console.log(e);
                    }
                }
                else {
                    $scope.filterByContractStatus = filterByContractStatus;
                    try {
                        $("#memberTemplateGrid").data("kendoGrid").dataSource.read();
                    } catch (e) {
                        console.log(e);
                    }
                }

            };


            $scope.setInitialStat = function () {
                uncheckAllMember();
            };
            $scope.isOpenMemberSlider = false;

            $scope.OpenAddMemberSlider = function () {
                function filterTabClick() {
                    $(".msg-tabs-wrapper .thisSliderTab").hide();
                    $(".msg-tabs-wrapper .clickhereFilterByName").show();
                    $(".msg-tabs-wrapper .clickhereFilterByEvent").hide();
                    $('.msg-tabs-wrapper .current').removeClass('current');
                    $('.msg-tabs-wrapper .clickhereFilterByNameTab').addClass('current');
                };

                filterTabClick();

                $(".clickhereFilterByNameTab").click(function () {
                    filterTabClick();
                });

                $(".clickhereFilterByEventTab").click(function () {
                    $(".msg-tabs-wrapper .thisSliderTab").hide();
                    $(".msg-tabs-wrapper .clickhereFilterByEvent").show();
                    $(".msg-tabs-wrapper .clickhereFilterByName").hide();
                    $('.msg-tabs-wrapper .current').removeClass('current');
                });
                global.slideModalShow('#memberInMessage', '.page-header', 'M');
                setTimeout(function () {
                    divExpand('#secondpopup');
                }, 1000);
            };

            $scope.selectAllMember = function () {

                var len = $scope.memberList.length;

                if ($('#chk_mAll').prop('checked') == true) {
                    for (var i = 0; i < len; i++) {
                        if (!global.getMatchedCountByProperty($scope.memberListPush, 'Id', $scope.memberList[i].Id)) {
                            $scope.memberListPush.push({ Id: $scope.memberList[i].Id, Value: $scope.memberList[i].FullName, index: $scope.memberList[i].Id.split(":").join('') });
                            $('#member' + $scope.memberList[i].Id.split(":").join('')).prop('checked', true);
                        }
                    }
                }
                else {
                    for (var i = 0; i < len; i++) {

                        angular.forEach($scope.memberListPush, function (obj, key) {
                            angular.forEach($scope.memberList, function (dObj, key) {
                                if (obj.Id === dObj.Id) {
                                    var index = global.getMatchedIndexByObject($scope.memberListPush, 'Id', obj.Id)
                                    if (index >= 0) {
                                        $scope.memberListPush.splice(index, 1);
                                    }
                                }

                            });
                        });

                        $('#member' + $scope.memberList[i].Id.split(":").join('')).prop('checked', false);
                        $('#member' + $scope.memberList[i].Id.split(":").join('')).removeAttr('checked');
                    }
                }
            };

            $scope.selectAllEvent = function () {

                var len = $scope.eventList.length;

                if ($('#chk_EAll').prop('checked') == true) {
                    for (var i = 0; i < len; i++) {
                        if (!global.getMatchedCountByProperty($scope.memberListPush, 'Id', $scope.memberList[i].EventMetaId)) {
                            var EventMetaIdJoin = $scope.eventList[i].EventMetaId + ":EM";
                            var EventMetaIdIndex = $scope.eventList[i].EventMetaId + "EM";
                            $scope.memberListPush.push({ Id: EventMetaIdJoin, Value: $scope.memberList[i].FullName, index: EventMetaIdIndex });
                            $('#member' + $scope.eventList[i].EventMetaId + 'EM').prop('checked', true);
                        }
                    }
                }
                else {
                    for (var i = 0; i < len; i++) {
                        angular.forEach($scope.memberListPush, function (obj, key) {
                            angular.forEach($scope.eventList, function (dObj, key) {
                                if (obj.Id === (dObj.EventMetaId + ":EM")) {
                                    var index = global.getMatchedIndexByObject($scope.memberListPush, 'Id', obj.Id);
                                    if (index >= 0) {
                                        $scope.memberListPush.splice(index, 1);
                                    }
                                }

                            });
                        });

                        $('#member' + $scope.eventList[i].EventMetaId + 'EM').prop('checked', false);
                        $('#member' + $scope.eventList[i].EventMetaId + 'EM').removeAttr('checked');
                    }
                }
            };


            var uncheckAllMember = function () {

                angular.forEach($scope.memberListPush, function (item, key) {
                    $('#member' + item.Id.split(":").join('')).removeAttr('checked');
                });

                $scope.memberListPush = [];
                $scope.orginalMemberNameList = [];
            };

            $scope.checkboxCheckedMember = function (item, isTrue) {
                var checkBoxid = item.Id.split(":").join('');
                if (isTrue) {
                    $scope.memberListPush.push({ Id: item.Id, Value: item.FullName, index: checkBoxid });
                }
                else {
                    var index = global.getMatchedIndexByObject($scope.memberListPush, 'Id', item.Id);
                    if (index >= 0) {
                        $scope.memberListPush.splice(index, 1);
                    }
                }
            };

            $scope.checkboxCheckedEvent = function (item, isTrue) {
                var checkBoxEventId = item.EventMetaId + "EM";
                if (isTrue) {
                    $scope.memberListPush.push({ Id: item.EventMetaId + ":EM", Value: item.EventName, index: checkBoxEventId });
                }
                else {
                    var index = global.getMatchedIndexByObject($scope.memberListPush, 'Id', item.EventMetaId + ":EM");
                    if (index >= 0) {
                        $scope.memberListPush.splice(index, 1);
                    }
                }
            };

            $scope.IsRemoveItem = false;
            $scope.removeMember = function (item) {
                $scope.memberIdList = [];
                var index = global.getMatchedIndexByObject($scope.memberListPush, 'Id', item.Id);
                if (index >= 0) {
                    $scope.memberListPush.splice(index, 1);
                    $('#member' + item.index).prop('checked', false);
                }
                var Originalindex = global.getMatchedIndexByObject($scope.orginalMemberNameList, 'Id', item.Id);
                if (Originalindex >= 0) {
                    $scope.orginalMemberNameList.splice(index, 1);
                }
                angular.forEach($scope.memberListPush, function (obj, key) {
                    $scope.memberIdList.push(obj.Id)
                });
                $scope.IsRemoveItem = false;
            };

            $scope.saveAllMember = function () {
                //add Invitees data in orginal invitees list here//     
                $scope.memberIdList = [];
                angular.forEach($scope.memberListPush, function (obj, key) {
                    $scope.memberIdList.push(obj.Id);
                });
                angular.copy($scope.memberListPush, $scope.orginalMemberNameList);
                var configs = {
                    'z-index': '10080'
                };
                setTimeout(function () {
                    global.slideModalShow('#memberInMessage', '.page-header', 'M', configs);
                }, 500);
            };

            $scope.memberInMessageCloseBtn = function () {
                try {
                    angular.copy($scope.orginalMemberNameList, $scope.memberListPush);
                    var configs = {
                        'z-index': '10080'
                    };
                    angular.forEach($scope.memberList, function (item, key) {
                        $('#member' + item.Id.split(":").join('')).prop('checked', false);
                        $('#member' + item.Id.split(":").join('')).removeAttr('checked');
                    });
                    angular.forEach($scope.eventList, function (item, key) {
                        $('#member' + item.EventMetaId + 'EM').prop('checked', false);
                        $('#member' + item.EventMetaId + 'EM').removeAttr('checked');
                    });
                    $('#chk_EAll').prop('checked', false);
                    $('#chk_EAll').removeAttr('checked');
                    $('#chk_mAll').prop('checked', false);
                    $('#chk_mAll').removeAttr('checked');
                    global.slideModalShow('#memberInMessage', '.page-header', 'M', configs);
                }
                catch (e) {
                    global.slideModalShow('#memberInMessage', '.page-header', 'M', configs);
                }
            };

            var getAgeGroup = function () {
                API.get('/CommonLookup/GetGeneralLookupBySportsId/' + _sportsID + '/AGEGROUP').then(function (data) {
                    var length = data["AGEGROUP"].length;
                    var objAgeGroup = {};
                    var ageGroupList = data["AGEGROUP"];
                    for (var i = 0; i < length; i++) {
                        if (ageGroupList[i].Value == "All Ages") {
                            objAgeGroup = ageGroupList[i];
                            ageGroupList.splice(i, 1)
                            ageGroupList.unshift(objAgeGroup);
                        }
                    }
                    $scope.ageLevelList = ageGroupList;
                    $scope.AgeGroupId = ($scope.ageLevelList.length > 0) ? $scope.ageLevelList[0].Id : '';
                });

            };
            //getAgeGroup();

            $scope.searchByMemberName = function (isDateOfBirth) {
                $scope.isDateOfBirth = isDateOfBirth;
                $scope.isCheckedSrch = true;

                var grid = $("#memberTemplateGrid").data("kendoGrid");
                grid.dataSource.page(1);
            };

            $scope.getGroupMemberListView = function (item) {
                var orgGroupId = item.UserId;
                $scope.$broadcast("OpenGroupMemberListSlider", { OrgGroupId: orgGroupId, OrgGroupName: item.FullName });
            };

            function composeTabClick(apply) {
                $(".msg-tabs-wrapper .thisTab").hide();
                $(".msg-tabs-wrapper .clickhereEmailBox").show();
                $('.msg-tabs-wrapper .current').removeClass('current');
                $(".msg-tabs-wrapper .clickhereEmail").addClass('current');
                $scope._showDetailFlag = false;
                $scope._emailDetail = {};
                $scope.resetNewEmail();
                $scope.tempEmailState = '';
                $scope.tab = 'compose';
                $scope.pagination['PageNumber'] = 1;
                resetCheckAllBoxes();
            };

            composeTabClick();

            $(".clickhereEmail").click(function () {
                composeTabClick(true);
            });

            $(".clickhereEmailHistory").click(function () {
                $(".msg-tabs-wrapper .thisTab").hide();
                $(".msg-tabs-wrapper .clickhereEmailHistoryBox").show();
                $('.msg-tabs-wrapper .current').removeClass('current');
                $(this).addClass('current');
                $scope._showDetailFlag = false;
                $scope._emailDetail = {};
                $scope.pagination['PageNumber'] = 1;
                getSentEmails();
                $scope.tempEmailState = '';
                $scope.tab = 'sent';
                resetCheckAllBoxes();
            });

            $scope.$watch(
                function ($scope) {
                    return $scope.deleteSentIds.length;
                },
                function (newValue) {
                    if (newValue !== $scope._sentEmails.length) {
                        $('#chkSentAll').prop('checked', false);
                    }
                    else if ($scope._sentEmails.length !== 0) {
                        $('#chkSentAll').prop('checked', true);
                    }
                }
            );

            $scope.$watch(
                function ($scope) {
                    return $scope.selectedAdhocUserIds.length;
                },
                function (newValue) {
                    if (newValue !== $scope.adhocPlayerList.length) {
                        $('#chkContractStatusAll').prop('checked', false);
                    }
                    else if ($scope.adhocPlayerList.length !== 0) {
                        $('#chkContractStatusAll').prop('checked', true);
                    }
                }
            );

            $scope.memberInMessageCompExp = function () {
                global.slideModalMinMax('#memberInMessage', '.page-header', 'M');
            };


            setTimeout(function () {
                divExpand('#firstpopup');
                divExpand('#thirdpopup');
            }, 1000);

            $(document).on('click', '#memberInMessageCloseBtn , #memberInMessageTitleBar .save-edit', function () {
                $('#secondpopup .added-invities-section-toggle').unbind('click');
            });


            $(document).on('click', 'body', function () {
                if ($('#secondpopup').find('.added-invities-section').height() > 170) {
                    $('#secondpopup').find('.added-invities-section-toggle').css({ 'display': 'block' });
                    $('#secondpopup').find('.added-invities-section-toggle > i.fa').addClass('fa-chevron-circle-up');
                    // console.log('sec if');
                }
                else {
                    $('#secondpopup').find('.added-invities-section-toggle').css({ 'display': 'none' });
                    $('#secondpopup').find('.added-invities-section-toggle > i.fa').addClass('fa-chevron-circle-down');
                    //console.log('sec else');
                }
                if ($('#firstpopup').find('.added-invities-section').height() > 170) {
                    $('#firstpopup').find('.added-invities-section-toggle').css({ 'display': 'block' });
                    $('#firstpopup').find('.added-invities-section-toggle > i.fa').addClass('fa-chevron-circle-up');
                }
                else {
                    $('#firstpopup').find('.added-invities-section-toggle').css({ 'display': 'none' });
                    $('#firstpopup').find('.added-invities-section-toggle > i.fa').addClass('fa-chevron-circle-down');
                }
                if ($('#thirdpopup').find('.added-invities-section').height() > 170) {
                    $('#thirdpopup').find('.added-invities-section-toggle').css({ 'display': 'block' });
                    $('#thirdpopup').find('.added-invities-section-toggle > i.fa').addClass('fa-chevron-circle-up');
                }
                else {
                    $('#thirdpopup').find('.added-invities-section-toggle').css({ 'display': 'none' });
                    $('#thirdpopup').find('.added-invities-section-toggle > i.fa').addClass('fa-chevron-circle-down');
                }

            });
            global.sliderResize();


            ///////// recruiting slider
            $scope._contactListPush = [];
            $scope.orginalRecruitingCoachList = [];
            $scope.selectAllRecruitingContacts = function () {

                var len = $scope._contactList.length;

                if ($('#chk_allContacts').prop('checked') == true) {
                    for (var i = 0; i < len; i++) {
                        if (!global.getMatchedCountByProperty($scope._contactListPush, 'RecruitingCoachId', $scope._contactList[i].RecruitingCoachId)) {
                            $scope._contactListPush.push({ RecruitingCoachId: $scope._contactList[i].RecruitingCoachId, Value: $scope._contactList[i].FullName, index: $scope._contactList[i].RecruitingCoachId });
                            $('#contact' + $scope._contactList[i].RecruitingCoachId).prop('checked', true);
                        }
                    }
                }
                else {
                    for (var i = 0; i < len; i++) {

                        angular.forEach($scope._contactListPush, function (obj, key) {
                            angular.forEach($scope._contactList, function (dObj, key) {
                                if (obj.RecruitingCoachId === dObj.RecruitingCoachId) {
                                    var index = global.getMatchedIndexByObject($scope._contactListPush, 'RecruitingCoachId', obj.RecruitingCoachId)
                                    if (index >= 0) {
                                        $scope._contactListPush.splice(index, 1);
                                    }
                                }
                            });
                        });

                        $('#contact' + $scope._contactList[i].RecruitingCoachId).prop('checked', false);
                        $('#contact' + $scope._contactList[i].RecruitingCoachId).removeAttr('checked');
                    }
                }
            };

            var uncheckAllRecruitingContacts = function () {

                angular.forEach($scope._contactListPush, function (item, key) {
                    $('#contact' + item.RecruitingCoachId).removeAttr('checked');
                });

                $scope._contactListPush = [];
                $scope.orginalRecruitingCoachList = [];
            };

            $scope.onSelectRecruitingContact = function (item, isChecked) {
                var index = global.getMatchedIndexByObject($scope._contactListPush, 'RecruitingCoachId', item.RecruitingCoachId);
                if (isChecked) {
                    if (index < 0) {
                        $scope._contactListPush.push({ RecruitingCoachId: item.RecruitingCoachId, Value: item.CoachName, index: item.RecruitingCoachId });
                    }
                }
                else {
                    if (index >= 0) {
                        $scope._contactListPush.splice(index, 1);
                    }
                }
            };
            $scope.IsRemoveContact = false;
            $scope.removeRecruitingContact = function (item) {
                $scope.contactIdList = [];
                var index = global.getMatchedIndexByObject($scope._contactListPush, 'RecruitingCoachId', item.RecruitingCoachId)
                if (index >= 0) {
                    $scope._contactListPush.splice(index, 1);
                    $('#contact' + item.index).prop('checked', false);
                }
                angular.forEach($scope._contactListPush, function (obj, key) {
                    $scope.contactIdList.push(obj.RecruitingCoachId)
                });

                $scope.IsRemoveContact = false;
            };

            $scope.saveAllRecruitingContact = function () {
                //add Invitees data in orginal invitees list here//     
                $scope.contactIdList = [];
                angular.forEach($scope._contactListPush, function (obj, key) {
                    $scope.contactIdList.push(obj.RecruitingCoachId)
                });
                angular.copy($scope._contactListPush, $scope.orginalRecruitingCoachList);
                setTimeout(function () {
                    global.slideModalShow('#recruitingContact', '.page-header', 'L');
                }, 500);
            };

            $scope.handleSelectAllContacts = function () {
                //console.log($scope._contactList);
                var len = $scope._contactList.length;
                if ($('#chk_allContacts').prop('checked') == true) {
                    for (var i = 0; i < len; i++) {
                        if (!global.getMatchedCountByProperty($scope._contactListPush, 'RecruitingCoachId', $scope._contactList[i].RecruitingCoachId)) {
                            $scope._contactListPush.push({ RecruitingCoachId: $scope._contactList[i].RecruitingCoachId, Value: $scope._contactList[i].CoachName, index: $scope._contactList[i].RecruitingCoachId });
                            $('#contact' + $scope._contactList[i].RecruitingCoachId).prop('checked', true);
                        }
                    }
                }
                else {
                    for (var i = 0; i < len; i++) {

                        angular.forEach($scope._contactListPush, function (obj, key) {
                            angular.forEach($scope._contactList, function (dObj, key) {
                                if (obj.RecruitingCoachId === dObj.RecruitingCoachId) {
                                    var index = global.getMatchedIndexByObject($scope._contactListPush, 'RecruitingCoachId', obj.RecruitingCoachId)
                                    if (index >= 0) {
                                        $scope._contactListPush.splice(index, 1);
                                    }
                                }

                            });
                        });

                        $('#contact' + $scope._contactList[i].RecruitingCoachId).prop('checked', false);
                        $('#contact' + $scope._contactList[i].RecruitingCoachId).removeAttr('checked');
                    }
                }
            }

            $scope._viewGroupMembers = function (item) {
                var orgId = item.ID.split(":")[0];
                $scope.$broadcast("OpenGroupMemberListSlider", { OrgGroupId: orgId, OrgGroupName: item.Name });
            }

            $scope.selectRecruiters = function () {
                //$scope._refreshRecruitingCoachGrid();
                global.slideModalShow('#recruitingContact', '.page-header', 'L');
            };

            $scope.goBackToEmailList = function () {
                $scope._showDetailFlag = false;
                $scope._emailDetail = {};
            }

            //Add Recruiting coach (same code as RecruitingCoachCtrl.js)

            $scope.TitleList = [];
            $scope.Heading = '';
            $scope._RecruitingCoachList = [];
            $scope._SportsList = [];

            var initRecruitingCoach = function () {
                $scope._recruitingCoach = {
                    RecruitingCoachId: 0,
                    CoachName: "",
                    OrganizationId: _orgId,
                    Address: "",
                    PhoneNo: "",
                    Email: "",
                    Institute: "",
                    DesignationId: "",
                    DesignationName: "",
                    Notes: "",
                    SportsId: ""
                };
            }
            initRecruitingCoach();

            var getSportsList = function () {
                API.get("/SportsType").then(function (data) {
                    $scope._SportsList = data;
                });

            };
            getSportsList();

            var GetOrgCoachTitleLookupJson = function () {
                API.get('/OrganizationLookup/GetOrgCoachTitleLookupJson/' + _orgId + '/All').then(function (data) {
                    $scope.TitleList = data.COACHTITLE;
                });
            }; GetOrgCoachTitleLookupJson();

            $scope.SaveRrcruitingCoach = function () {
                API.post('/organization/SaveRecruitingCoach', JSON.stringify($scope._recruitingCoach)).then(function (data) {
                    initRecruitingCoach();
                    $scope.RecruitingCoachCreateSliderCloseBtn();
                    $scope._refreshRecruitingCoachGrid("");
                });
            };

            $scope.DeleteRecruitingCoach = function (RecruitingCoachId) {
                console.log(RecruitingCoachId);

                if (confirm('Do you want to delete?')) {
                    API.delete('/Organization/DeleteRecruitingCoach/' + RecruitingCoachId).then(function (data) {
                        $scope._refreshRecruitingCoachGrid("");
                    });
                }
            };

            $scope.OpenRecruitingCoachCreateSlider = function () {
                $scope.Heading = "Add Recruiting Coach";
                global.slideModalShow('#RecruitingCoachCreateSlider', '.page-header', 'S');

            };

            $scope.OpenEditRecruitingCoachCreateSlider = function (dataItem) {
                console.log(dataItem);
                $scope.Heading = "Edit Recruiting Coach";
                global.slideModalShow('#RecruitingCoachCreateSlider', '.page-header', 'S');

                $scope._recruitingCoach.CoachName = dataItem.CoachName;
                $scope._recruitingCoach.DesignationId = dataItem.DesignationId;
                $scope._recruitingCoach.Institute = dataItem.Institute;
                $scope._recruitingCoach.Address = dataItem.Address;
                $scope._recruitingCoach.SportsId = dataItem.SportsId;
                $scope._recruitingCoach.Email = dataItem.Email;
                $scope._recruitingCoach.PhoneNo = dataItem.PhoneNo;
                $scope._recruitingCoach.Notes = dataItem.Notes;
                $scope._recruitingCoach.RecruitingCoachId = dataItem.RecruitingCoachId;
            };

            $scope.RecruitingCoachCreateSliderCloseBtn = function () {
                global.slideModalShow('#RecruitingCoachCreateSlider', '.page-header', 'S');
                $('#RecruitingCoachCreateSlider.popupSlide').attr('size', '');
            }

            $scope.RecruitingCoachCreateSliderCompExp = function () {
                global.slideModalMinMax('#RecruitingCoachCreateSlider', '.page-header', 'S');

            }

            //slider
            $scope._contactList = [];
            var selectedRecruiters = [];

            $scope.searchTextRecruitingCoach = "";
            $scope._getFromAllOrganization = false;

            setTimeout(function () {

                $scope.recruitingCoachGridOptions = {

                    dataSource: {
                        schema: {
                            data: function (data) {
                                $scope._contactList = [];
                                var checkListCount = 0;
                                var dataList = data["RecruitingCoachList"];

                                angular.forEach($scope._contactListPush, function (obj, key) {
                                    angular.forEach(dataList, function (dObj, key) {
                                        if (obj.RecruitingCoachId === dObj.RecruitingCoachId) {
                                            checkListCount = checkListCount + 1;
                                            setTimeout(function () {
                                                $('#contact' + obj.RecruitingCoachId).prop('checked', true);
                                            }, 200);
                                        }
                                    });
                                });

                                if (dataList.length === checkListCount) {
                                    $('#chk_allContacts').prop('checked', true);
                                }
                                else {
                                    $('#chk_allContacts').prop('checked', false);
                                }

                                $scope._contactList = data["RecruitingCoachList"];
                                return data["RecruitingCoachList"];
                            },
                            total: function (data) {
                                return data["Pagination"].TotalRecords;
                            }
                        },
                        transport: {
                            read: function (e) {
                                var dir = "";
                                var field = "";
                                var search = "";
                                if (e.data.sort != undefined && e.data.sort[0] != undefined) {
                                    field = e.data.sort[0].field;
                                    dir = e.data.sort[0].dir;
                                }

                                var requestData = {
                                    PageNumber: e.data.page,
                                    PageSize: e.data.pageSize,
                                    OrganizationId: _orgId,
                                    SearchText: $scope.searchTextRecruitingCoach,
                                    Dir: dir,
                                    Field: field,
                                    ShowAll: 0,
                                    GetFromAllOrganization: $scope._getFromAllOrganization
                                };

                                API.getWithParams('/organization/GetRecruitingCoachListV2', requestData).then(function (data) {
                                    if (data) {
                                        e.success(data.Data);
                                    }
                                });
                            }
                        },
                        serverPaging: true,
                        serverSorting: true
                    },
                    pageable: {
                        pageSize: 20,
                        pageSizes: [20, 50, 100]
                    },
                    sortable: true,
                    columns: [
                        {
                            headerTemplate: '<input type="checkbox" class="k-checkbox" id="chk_allContacts" ng-click="handleSelectAllContacts()" ng-model="isAllContactChecked" /> <label class="k-checkbox-label" for="chk_allContacts"></label>',
                            width: 30
                        },
                        { field: "CoachName", title: "Name", width: 150 },
                        { field: "DesignationName", title: "Title", width: 120 },
                        { field: "Institute", title: "Institute", width: 150 },
                        { field: "SportsName", title: "Sport", width: 80 },
                        { field: "Address", title: "Address", width: 100 },
                        { field: "PhoneNo", title: "Phone", width: 120 },
                        { field: "Email", title: "Email", width: 180 },
                        { field: "OrganizationName", title: "Added From", width: 100 },
                        { field: "Notes", title: "Notes", width: 100 },
                        { field: "Action", title: "Action", width: 90 }
                    ],
                    rowTemplate: kendo.template($("#recruitingGrid_RowTemplate").html())
                };

            }, 1000);



            $scope._refreshRecruitingCoachGrid = function (txt) {
                $scope.searchTextRecruitingCoach = txt || "";
                var grid = $("#recruitingCoachGrid").data("kendoGrid");
                grid.dataSource.page(1);
            }

            $scope._showCoachesFromAllOrg = function () {
                $scope._getFromAllOrganization = !$scope._getFromAllOrganization;
                var grid = $("#recruitingCoachGrid").data("kendoGrid");
                grid.dataSource.page(1);
            }

            var getSelectedRecruiterIds = function () {
                selectedRecruiters = [];
                for (var i = 0; i < $scope._contactList.length; i++) {
                    if ($("#chk_Recruiter" + $scope._contactList[i].RecruitingCoachId).prop("checked") === true) {
                        selectedRecruiters.push($scope._contactList[i].RecruitingCoachId);
                    }
                }
            };
            var isOpenPrevSlider = false;
            $scope.emailContactsToRecruiters = function (isPreviewOnly) {

                var recruiterIdList = [], memberIdList = [];
                for (var i = 0; i < $scope.memberListPush.length; i++) {
                    memberIdList.push($scope.memberListPush[i].Id);
                }

                for (var i = 0; i < $scope._contactListPush.length; i++) {
                    recruiterIdList.push($scope._contactListPush[i].RecruitingCoachId);
                }

                //if (!recruiterIdList.length) {
                //    return;
                //}
                var obj = {
                    OrganizationId: _orgId,
                    Members: memberIdList,
                    RecruitingCoach: recruiterIdList,
                    Subject: $scope._newEmail.Subject,
                    Text: $scope._newEmail.Text,
                    DisplayFields: $scope.field.SelectedListFieldCommaSprtValue,
                    OrgSportsName: localStorage._OrgSportsName || ""
                };

                if (isPreviewOnly) {
                    obj.IsPreviewMessage = true;
                } else {
                    obj.IsPreviewMessage = false;
                }
                API.post("/Message/SendUserProfileToEmail", JSON.stringify(obj),
                    {
                        HideSuccessMsgForMsgCodes: ["PRE"]
                    }).then(function (data) {
                        if (isPreviewOnly) {
                            $scope.field.PreviewMessageBody = data.Data;
                            isOpenPrevSlider = true;
                            global.slideModalShow('#previewMessageSlider', '.page-header', 'L');
                        }
                        else {
                            $("#chk_allContacts").prop("checked", false);
                            uncheckAllMember();
                            $scope.resetNewEmail();
                            $scope._contactListPush = [];
                            selectedRecruiters = [];
                            $scope.handleSelectAllContacts();
                            if (isOpenPrevSlider) {
                                global.slideModalShow('#previewMessageSlider', '.page-header', 'L');
                            }
                            isOpenPrevSlider = false;
                        }
                    }, function (err) {

                    });
            };

            $scope.recruitingContactCloseBtn = function (e) {
                try {
                    angular.copy($scope.orginalRecruitingCoachList, $scope._contactListPush);
                    angular.forEach($scope._contactList, function (item, key) {
                        $('#contact' + item.RecruitingCoachId).prop('checked', false);
                        $('#contact' + item.RecruitingCoachId).removeAttr('checked');
                    });
                    $('#chk_allContacts').prop('checked', false);
                    $('#chk_allContacts').removeAttr('checked');
                    global.slideModalShow('#recruitingContact', '.page-header', 'L');
                } catch (e) {
                    global.slideModalShow('#recruitingContact', '.page-header', 'L');
                }

            };

            $scope.recruitingContactCompExp = function () {
                global.slideModalMinMax('#recruitingContact', '.page-header', 'L');
            };


            $scope.field = {
                ListOfFields: [],
                LstOfSelectedFields: [],
                SelectedListFieldCommaSprtValue: '',
                PreviewMessageBody: ''
            };

            //select fields
            $scope.field.ListOfFields = [
                {
                    LName: 'isImage',
                    DName: 'Image',
                    Value: true,
                    DpOrder: 1
                },
                {
                    LName: 'isPlayerName',
                    DName: 'Player Name',
                    Value: true,
                    DpOrder: 2
                },
                {
                    LName: 'isGender',
                    DName: 'Gender',
                    Value: true,
                    DpOrder: 3
                },
                {
                    LName: 'isDob',
                    DName: 'Date Of Birth',
                    Value: true,
                    DpOrder: 4
                },
                {
                    LName: 'isGraduation',
                    DName: 'Graduation',
                    Value: true,
                    DpOrder: 5
                },
                {
                    LName: 'isPhone',
                    DName: 'Phone',
                    Value: false,
                    DpOrder: 6
                },
                {
                    LName: 'isEmail',
                    DName: 'Email',
                    Value: false,
                    DpOrder: 7
                },
                {
                    LName: 'isNotes',
                    DName: 'Notes',
                    Value: false,
                    DpOrder: 8
                },
                {
                    LName: 'isCommittedStatus',
                    DName: 'Committed Status',
                    Value: false,
                    DpOrder: 9
                },
                {
                    LName: 'isPosition',
                    DName: 'Position',
                    Value: false,
                    DpOrder: 10
                },
                {
                    LName: 'isProfessionalExperience',
                    DName: 'Professional Experience',
                    Value: false,
                    DpOrder: 11
                },
                {
                    LName: 'isHeight',
                    DName: 'Height',
                    Value: true,
                    DpOrder: 12
                },
                {
                    LName: 'isWeight',
                    DName: 'Weight',
                    Value: true,
                    DpOrder: 13
                },
                {
                    LName: 'isSat',
                    DName: 'SAT Score',
                    Value: false,
                    DpOrder: 14
                },
                {
                    LName: 'isGpa',
                    DName: 'GPA',
                    Value: false,
                    DpOrder: 15
                },
                {
                    LName: 'isAct',
                    DName: 'ACT Score',
                    Value: false,
                    DpOrder: 16
                },
                {
                    LName: 'isPAL',
                    DName: 'Player Activity Log',
                    Value: false,
                    DpOrder: 17
                },
                {
                    LName: 'isPDoc',
                    DName: 'Player Documents',
                    Value: false,
                    DpOrder: 18
                },
                {
                    LName: 'isPSrv',
                    DName: 'Survey',
                    Value: false,
                    DpOrder: 19
                }

            ];

            //var byName = arrayOfObjects.slice(0);
            $scope.field.ListOfFields.sort(function (a, b) {
                var x = a.DName.toLowerCase();
                var y = b.DName.toLowerCase();
                return x < y ? -1 : x > y ? 1 : 0;
            });

			$scope.getLimits = function (array) {
				return [
					Math.floor(array.length / 2) + 1,
					-Math.floor(array.length / 2)
				];
			};

            $scope.getListToCommaSepString = function (val) {
                var tempList = [];
                angular.forEach($scope.field.LstOfSelectedFields, function (lstItem, key) {
                    tempList.push(lstItem.LName);
                    $scope.field.SelectedListFieldCommaSprtValue = tempList.toString();
                });
                if (val) {
                    $scope.selectFieldsSliderCloseBtn();
                }
            };
            var setDefaultSelectedField = function () {
                $scope.field.LstOfSelectedFields = [];
                angular.forEach($scope.field.ListOfFields, function (lstItem, key) {
                    if (lstItem.Value) {
                        var model = {};
                        model.DName = lstItem.DName;
                        model.LName = lstItem.LName;
                        $scope.field.LstOfSelectedFields.push(model);
                    }
                });
                $scope.getListToCommaSepString();
            }; setDefaultSelectedField();

            $scope.previewMessageSliderCloseBtn = function () {
                isOpenPrevSlider = false;
                global.slideModalShow('#previewMessageSlider', '.page-header', 'L');
            };

            $scope.getCurrentFieldItem = function (item) {



                if (item.Value) {
                    var model = {};
                    model.DName = item.DName;
                    model.LName = item.LName;
                    $scope.field.LstOfSelectedFields.push(model);
                } else {
                    angular.forEach($scope.field.LstOfSelectedFields, function (lstItem, key) {
                        if (lstItem.LName == item.LName) {
                            $scope.field.LstOfSelectedFields.splice(key, 1);
                        }
                    });
                }



            };

            $scope.selectPlayerEvaluation = function (isPE) {

                if (isPE) {
                    var model = {};
                    model.DName = "Player Evaluation";
                    model.LName = "isPE";
                    $scope.field.LstOfSelectedFields.push(model);
                } else {
                    angular.forEach($scope.field.LstOfSelectedFields, function (lstItem, key) {
                        if (lstItem.LName == "isPE") {
                            $scope.field.LstOfSelectedFields.splice(key, 1);
                        }
                    });
                }

            };

            $scope.selectPlayerHH = function (isHH) {

                if (isHH) {
                    var model = {};
                    model.DName = "Hitter Handicap";
                    model.LName = "isHH";
                    $scope.field.LstOfSelectedFields.push(model);
                } else {
                    angular.forEach($scope.field.LstOfSelectedFields, function (lstItem, key) {
                        if (lstItem.LName == "isHH") {
                            $scope.field.LstOfSelectedFields.splice(key, 1);
                        }
                    });
                }

            };

            $scope.removeField = function (item) {
                var i = $scope.field.LstOfSelectedFields.indexOf(item);
                if (i != -1) {
                    $scope.field.LstOfSelectedFields.splice(i, 1);
                    angular.forEach($scope.field.ListOfFields, function (lstItem, key) {
                        if (lstItem.LName == item.LName) {
                            lstItem.Value = false;
                        }
                    });
                }
            };
            $scope.openFieldSlider = function () {
                global.slideModalShow('#selectFieldsSlider', '.page-header', 'S');
            };

            $scope.selectFieldsSliderCloseBtn = function () {
                global.slideModalShow('#selectFieldsSlider', '.page-header', 'S');
            };


            //$scope.previewMessage = function () {

            //    var obj = {
            //        OrganizationId: _orgId,
            //        Members: memberIdList,
            //        RecruitingCoach: recruiterIdList,
            //        Subject: $scope._newEmail.Subject,
            //        Text: $scope._newEmail.Text,
            //        DisplayFields: $scope.field.SelectedListFieldCommaSprtValue,
            //        IsPreviewMessage:true
            //    };

            //    API.post("/Message/SendUserProfileToEmail", JSON.stringify(obj)).then(function (data) {

            //        console.log(JSON.stringify(data));
            //        //$("#chk_allContacts").prop("checked", false);
            //        //uncheckAllMember();
            //        //$scope.resetNewEmail();
            //        //$scope._contactListPush = [];
            //        //selectedRecruiters = [];

            //        //$scope.handleSelectAllContacts();
            //    });

            // };

            $timeout(function () {
                //$('#templateIdMsg').css('float', 'right');
                $('#templateIdMsg').parent().css('float', 'right');
            }, 1000);

        }]);

})(angular.module('AdminCoachModuleSPA')); 