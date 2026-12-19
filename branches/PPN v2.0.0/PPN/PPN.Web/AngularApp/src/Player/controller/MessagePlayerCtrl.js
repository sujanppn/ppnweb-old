
(function (module) {

	module.controller('MessagePlayerCtrl', ['$scope', 'API', 'FileService','$location', '$window', '$rootScope',
		function ($scope, API, FileService, $location, $window, $rootScope) {

            $window.document.title = "Messages";

            var userType = localStorage['_UserType'];

            var _orgId = 0;
            if (localStorage._OrgId) {
                _orgId = localStorage._OrgId;
            }

            var _sportsID = 0;
            if (localStorage._UserType == 'Player') {
                if (localStorage._OrgSportsId && localStorage._OrgSportsId !== '0') {
                    _sportsID = localStorage._OrgSportsId;
                }
            }

            $scope._userType = localStorage._UserType;

            var _seasonId = 0;
            if (localStorage._OrgSeasonId) {
                _seasonId = localStorage._OrgSeasonId;
            }

            $scope._inboxMsg = [];
            $scope._sentMsg = [];
            $scope._draftMsg = [];
            $scope._newMsg = {};
            $scope._msgDetail = {};
            $scope.deleteInboxIds = [];
            $scope.deleteSentIds = [];
            $scope.deleteDraftIds = [];
            $scope._replyMsg = {
                Text: ''
            };
            $scope._showDetailFlag = false;
            $scope.tempMsgState = '';
            $scope.pagination = {
                PageNumber: 1,
                PageSize: 10,
                TotalRecords: 0,
                TotalPages: 0
            };
            $scope.tab = 'inbox';
            $scope.draftGuid = "";
            $scope.adhocVisible = false;
            $scope.myFullName = localStorage._FirstName + " " + localStorage._LastName;

            //Signature setting
            $scope.setting = {};
            $scope.useSignature = false;
            $scope.guidForDelete = '';

            var resetCheckAllBoxes = function () {
                $scope.deleteInboxIds = [];
                $scope.deleteSentIds = [];
                $scope.deleteDraftIds = [];
                $('input.msg:checkbox').prop('checked', false);
            };
            resetCheckAllBoxes();

            var checkSignatureSetting = function (type) {
                var defSnippetHtml = '<p></p><p></p><div>--------</div>';
                if (type === 'F') {
                    var fwdTemplate = '<br/><br/><br/>----------Forwarded message----------------<br/>' +
                        'From: ' + $scope._msgDetail.AuthorName + '<br/>' +
                        'Date: ' + moment($scope._msgDetail.SentOnUtc).format('dddd, MMMM Do YYYY, h:mm:ss a') + '<br/>' +
                        'Subject: ' + $scope._msgDetail.Subject + '<br/>' +
                        'To: ' + $scope.myFullName + '<br/>' + 'Message: ';

                    //angular.forEach($scope._msgDetail.InviteesList, function (obj, key) {
                    //    if (key > 0) {
                    //        fwdTemplate += ', ';
                    //    }
                    //    fwdTemplate += '<span>' + obj.InviteeName + '</span>';
                    //});
                    fwdTemplate += '';

                    if ($scope.useSignature) {
                        $scope._replyMsg.Text = fwdTemplate + $scope._msgDetail.Message + '<br/>' + + defSnippetHtml + $scope.setting.Signature;
                    }
                    else {
                        $scope._replyMsg.Text = fwdTemplate + $scope._msgDetail.Message + '<br/>';
                    }
                }
                else if (type === 'R') {
                    var fwdTemplate = '<br/><br/><br/>----------Reply for message----------------<br/>' +
                            'From: ' + $scope._msgDetail.AuthorName + '<br/>' +
                            'Date: ' + moment($scope._msgDetail.SentOnUtc).format('dddd, MMMM Do YYYY, h:mm:ss a') + '<br/>' +
                            'Subject: ' + $scope._msgDetail.Subject + '<br/>' +
                            'To: ' + $scope.myFullName + '<br/>' + 'Message: ';
                    fwdTemplate += '';

                    if ($scope.useSignature) {
                        $scope._replyMsg.Text = fwdTemplate + $scope._msgDetail.Message + '<br/>' + defSnippetHtml + $scope.setting.Signature;
                    }
                    else {
                        $scope._replyMsg.Text = fwdTemplate + $scope._msgDetail.Message + '<br/>';
                        // $scope.$apply();
                    }
                }
                else {
                    if ($scope.useSignature) {
                        $scope._newMsg.Text = defSnippetHtml + $scope.setting.Signature;
                    }
                    else {
                        $scope._newMsg.Text = '';
                    }
                }
            };

            var getInboxMsg = function () {
                API.get('/Message/GetInbox?PageNumber=' + $scope.pagination['PageNumber'] + "&PageSize=" + $scope.pagination['PageSize']).then(function (data) {
                    //console.log(data);
                    if (data !== undefined && data !== null) {
                        $scope._inboxMsg = data['InboxMessageList'];
                        $scope.pagination = data['Pagination'];
                    }
                });
            };

            var getSentMsg = function () {
                API.get('/Message/GetSentMessages?PageNumber=' + $scope.pagination['PageNumber'] + "&PageSize=" + $scope.pagination['PageSize']).then(function (data) {
                    //console.log(data);
                    if (data !== undefined && data !== null) {
                        $scope._sentMsg = data['SentMessageList'];
                        $scope.pagination = data['Pagination'];
                    }
                });
            };

            var getDraftMsg = function () {
                API.get('/Message/GetDrafts?PageNumber=' + $scope.pagination['PageNumber'] + "&PageSize=" + $scope.pagination['PageSize']).then(function (data) {
                    //console.log(data);
                    if (data !== undefined && data !== null) {
                        $scope._draftMsg = data['SentMessageList'];
                        $scope.pagination = data['Pagination'];
                    }
                });
            };

            $scope.resetNewMsg = function () {
                $scope._newMsg = {
                    Recipients: [],
                    Subject: '',
                    Text: '',
                    MessageState: 'N',
                    ParentId: '',
                    PrivateMessageGuid: ''
                };
            };

            $scope._resendMessage = function (type) {
                if (type === 'R') {
                    $scope._replyMsg.MessageState = 'R';
                    $scope._replyMsg.Recipients = [];

                    angular.forEach($scope.recipientListPush, function (item, key) {
                        $scope._replyMsg.Recipients.push(item.Id);
                    });
                }
                else if (type === 'F') {
                    $scope._replyMsg.MessageState = 'F';
                    $scope._replyMsg.Recipients = [];

                    angular.forEach($scope.recipientListPush, function (item, key) {
                        $scope._replyMsg.Recipients.push(item.Id);
                    });
                }

                $scope._replyMsg.Subject = $scope._msgDetail.Subject;
                $scope._replyMsg.ParentId = $scope._msgDetail.GUID;
                $scope._replyMsg.PrivateMessageGuid = "";//$scope._msgDetail.GUID;

                API.post('/Message/SendMessage', JSON.stringify($scope._replyMsg)).then(function (data) {
                    //console.log(data);
                    $scope.recipientListPush = [];
                    $scope._msgDetail = {};
                    $scope._replyMsg = {};
                    if ($scope.tab === 'sent') {
                        $scope.goBackToMsgList('sent');
                    }
                    else {
                        $scope.goBackToMsgList('inbox');
                    }
                });
            };

            $scope._sendMessage = function (type) {
                $scope._newMsg.Recipients = [];
                angular.forEach($scope.recipientListPush, function (item, key) {
                    $scope._newMsg.Recipients.push(item.Id);
                });

                if (type === 'draft') {
                    $scope._newMsg.MessageState = 'D';
                }

                if (type === 'mail') {
                    $scope._newMsg.SendMessageAndMail = true;
                }

                var isValid = true;
                API.post('/Message/SendMessage', JSON.stringify($scope._newMsg), { DefaultSuccessMessage: "Message sent successfully." }).then(function (data) {
                    $scope.resetNewMsg();
                    uncheckAllRecipient();
                    $scope.goBackToMsgList('compose');
                });
            };

            $scope._getMsgDetail = function (Id, tab) {
                $scope.guidForDelete = '';
                $scope.guidForDelete = Id;

                API.get('/Message/GetMessageDetails/' + Id).then(function (data) {
                    //console.log(data);

                    if (data !== undefined && data !== null) {
                        $scope._msgDetail = data;

                        $scope._showDetailFlag = true;
                        if (tab === 'inbox') {
                            $scope.tab = 'inbox';
                            $(".thisTab").hide();
                            $('.current').removeClass('current');
                            $('.clickhereInbox').addClass('current');
                        }

                        var recipientSource = [];
                        $scope.recipientListPush = [];
                        $scope.orginalRecipientNameList = [];
                        if (tab == 'sent') {
                            angular.forEach(data['InviteesList'], function (obj, key) {
                                var model = {};
                                model.Id = obj.InviteeId + ":" + obj.InviteeType;
                                model.Value = obj.InviteeName;
                                $scope.recipientListPush.push(model);
                                $scope.orginalRecipientNameList.push(model);
                            });
                        }
                        if (tab == 'inbox') {
                            var model = {}
                            //  $scope._replyMsg.Recipients.push($scope._msgDetail.AuthorId + ':I');
                            model.Id = $scope._msgDetail.AuthorId + ':I';
                            model.Value = $scope._msgDetail.AuthorName;
                            $scope.recipientListPush.push(model);
                            $scope.orginalRecipientNameList.push(model);
                        }

                    }
                });
            };

            $scope._getDraftDetail = function (guid) {
                composeTabClick(false);
                API.get('/Message/GetMessageDetails/' + guid, { ShowLoader: true }).then(function (data) {

                    if (data !== undefined && data !== null) {

                        $scope._newMsg = {
                            Recipients: [],
                            Subject: data['Subject'],
                            Text: data['Message'],
                            MessageState: 'N',
                            ParentId: '',
                            PrivateMessageGuid: guid
                        };

                        $scope.draftGuid = guid;

                        var recipientSource = [];
                        $scope.recipientListPush = [];
                        $scope.orginalRecipientNameList = [];

                        angular.forEach(data['InviteesList'], function (obj, key) {
                            recipientSource.push(obj.InviteeId + ":" + obj.InviteeType);

                            var model = {};
                            model.Id = obj.InviteeId + ":" + obj.InviteeType;
                            model.Value = obj.InviteeName;
                            $scope.recipientListPush.push(model);
                            $scope.orginalRecipientNameList.push(model);

                        });

                        setTimeout(function () {
                            $scope._newMsg.Recipients = recipientSource;
                        }, 0);
                    }
                });
			};

			//Amrit
			$scope.downloadPDF = function (files) {
				//console.log(files);
				FileService.download("/Message/GetFile/" + files.FileGuid, files.FileName);
			}

			//

            $scope._deleteInboxMsg = function () {
                if ($scope.deleteInboxIds.length === 0) {
                    return;
                }

                if (confirm("Are you sure you want to delete?")) {
                    API.post('/Message/DeleteInboxMessage', JSON.stringify({ MessageGuid: $scope.deleteInboxIds })).then(function (data) {
                        $scope.deleteInboxIds = [];
                        getInboxMsg();
                        resetCheckAllBoxes();
                    });
                }
            };

            $scope._handleInboxCheck = function (guid, index) {
                if (guid === 'all') {
                    if ($('#chkInboxAll').is(":checked")) {
                        $scope.deleteInboxIds = [];
                        for (var i = 0; i < $scope._inboxMsg.length; i++) {
                            $('#chkInbox_' + i).prop('checked', $('#chkInboxAll').is(":checked"));
                            $scope.deleteInboxIds.push($scope._inboxMsg[i].GUID);
                        }
                    }
                    else {
                        for (var i = 0; i < $scope._inboxMsg.length; i++) {
                            $('#chkInbox_' + i).prop('checked', $('#chkInboxAll').is(":checked"));
                            $scope.deleteInboxIds = [];
                        }
                    }
                }
                else {
                    if ($('#chkInbox_' + index).is(":checked")) {
                        $scope.deleteInboxIds.push(guid);
                    }
                    else {
                        $scope.deleteInboxIds.splice($.inArray(guid, $scope.deleteInboxIds), 1);
                    }
                }
            };

            $scope._handleSentMsgCheck = function (guid, index) {
                if (guid === 'all') {
                    if ($('#chkSentAll').is(":checked")) {
                        $scope.deleteSentIds = [];
                        for (var i = 0; i < $scope._sentMsg.length; i++) {
                            $('#chkSent_' + i).prop('checked', $('#chkSentAll').is(":checked"));
                            $scope.deleteSentIds.push($scope._sentMsg[i].GUID);
                        }
                    }
                    else {
                        for (var i = 0; i < $scope._sentMsg.length; i++) {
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

            $scope._handleDraftMsgCheck = function (guid, index) {
                if (guid === 'all') {
                    if ($('#chkDraftAll').is(":checked")) {
                        $scope.deleteDraftIds = [];
                        for (var i = 0; i < $scope._draftMsg.length; i++) {
                            $('#chkDraft_' + i).prop('checked', $('#chkDraftAll').is(":checked"));
                            $scope.deleteDraftIds.push($scope._draftMsg[i].GUID);
                        }
                    }
                    else {
                        for (var i = 0; i < $scope._draftMsg.length; i++) {
                            $('#chkDraft_' + i).prop('checked', $('#chkDraftAll').is(":checked"));
                            $scope.deleteDraftIds = [];
                        }
                    }
                }
                else {
                    if ($('#chkDraft_' + index).is(":checked")) {
                        $scope.deleteDraftIds.push(guid);
                    }
                    else {
                        $scope.deleteDraftIds.splice($.inArray(guid, $scope.deleteDraftIds), 1);
                    }
                }
            };

            $scope._deletePrivateMsg = function (type) {

                var model = {
                    MessageGuid: []
                };
                if (type === 'sent') {
                    if ($scope.deleteSentIds.length === 0) {
                        return;
                    }
                    else {
                        model.MessageGuid = $scope.deleteSentIds;
                    }
                }
                else if (type === 'draft') {
                    if ($scope.deleteDraftIds.length === 0) {
                        return;
                    }
                    else {
                        model.MessageGuid = $scope.deleteDraftIds;
                    }
                }

                if (confirm("Are you sure you want to delete?")) {
                    API.post('/Message/DeletePrivateMessage', JSON.stringify(model)).then(function (data) {
                        if (type === 'sent') {
                            $scope.deleteSentIds = [];
                            getSentMsg();
                        }
                        else if (type === 'draft') {
                            $scope.deleteDraftIds = [];
                            getDraftMsg();
                        }
                        resetCheckAllBoxes();
                    });
                }
            };

            $scope.goBackToMsgList = function (type) {
                if (type === 'inbox') {
                    $(".clickhereInbox").trigger('click');
                }
                else if (type === 'sent') {
                    $(".clickhereSentMail").trigger('click');
                }
                else if (type === 'draft') {
                    $(".clickhereAllMail").trigger('click');
                }
                else if (type === 'compose') {
                    $(".clickhereCompose").trigger('click');
                }
            };

            // length of guid = 36 with 4 hiphens included
            var hashURL = location.hash;

            if (hashURL.length > 1) {
                var tab = hashURL.substring(1, hashURL.lastIndexOf('#'));
                var detailGuid = hashURL.substring(hashURL.lastIndexOf('#') + 1, hashURL.length);
                if (detailGuid.length === 36) {
                    if (tab === 'draft') {
                        $scope._getDraftDetail(detailGuid);
                    }
                    else {
                        $scope._getMsgDetail(detailGuid, tab);
                    }
                }
            }
            else {
                getInboxMsg();
            }

            var initUrl = function () {
                var path = $location.search();
                if (typeof path.inbox !== 'undefined' && path.inbox !== "") {
                    var tabInbox = "inbox";
                    $scope._getMsgDetail(path.inbox, tabInbox);
                }
                else {
                    getInboxMsg();
                }
            };
            initUrl();

            ////add Recipient List by Template
            var clearFunction = function () {
                $scope.recipientFilter = {
                    Name: '',
                    Type: '',
                    GradYears: [],
                    AgeGroupIds: [],//($scope.ageLevelList && $scope.ageLevelList.length > 0) ? $scope.ageLevelList[0].Id : [],
                    CurrentSeasonOnly: true,
                    DobStart: '',
                    DobEnd: ''
                };
                $('#graduationYearId').val('');
                $('#playerAndTeamNameId').val('');
                $('#chk_pAll').prop('checked', false);
                $('#chk_pAll').removeAttr('checked');
            };
            clearFunction();

            $scope.recipientListPush = [];
            $scope.recipientList = [];
            $scope.orginalRecipientNameList = [];
            var recipientCount = 0;
            var isSaveRecipient = false;
            $scope.isDateOfBirth = false;

            var isGridSliser = false;
            $scope.recipient_kOptions = {
                dataSource: {
                    schema: {
                        data: function (data) {

                            var checkListCount = 0;
                            var dataList = data["TeamAndIndividuals"];
                            angular.forEach($scope.recipientListPush, function (obj, key) {

                                angular.forEach(dataList, function (dObj, key) {
                                    if (obj.Id === dObj.Id) {
                                        dObj.IsChecked = true;
                                        checkListCount = checkListCount + 1;
                                    }

                                });
                            });
                            if (dataList.length === checkListCount) {
                                $('#chk_pAll').prop('checked', true);
                            }
                            else {
                                $('#chk_pAll').prop('checked', false);
                            }
                            $scope.recipientList = dataList;
                            return data["TeamAndIndividuals"] || [];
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
                                    BirthDateFrom: $scope.recipientFilter.DobStart ? $scope.recipientFilter.DobStart : '',
                                    BirthDateTo: $scope.recipientFilter.DobEnd ? $scope.recipientFilter.DobEnd : '',
                                    FromCurrentSeasonOnly: false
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
                                    SearchText: $scope.recipientFilter.Name ? $scope.recipientFilter.Name : '',
                                    AgeGroupIdArray: $scope.recipientFilter.AgeGroupIds ? $scope.recipientFilter.AgeGroupIds.toString() : '',
                                    GraduationYearArray: $scope.recipientFilter.GradYears ? $scope.recipientFilter.GradYears.toString() : '',
                                    Type: $scope.recipientFilter.Type ? $scope.recipientFilter.Type : '',
                                    FromCurrentSeasonOnly: false
                                };
                            }

                            if (!isGridSliser)
                            {
                                e.success({ "Pagination": { TotalRecords: 0 }, "TeamAndIndividuals": [] });
                                return;
                            }

                            API.getWithParams('/Message/GetTeamAndIndividualWithFilter', filterOptions).then(function (data) {

                                if (data !== undefined && data !== null) {
                                    //  /$scope.orgPlayerList = data.Data.Players;
                                    e.success(data["Data"]);
                                }
                                else {
                                    e.success({ "Pagination": { TotalRecords: 0 }, "TeamAndIndividuals": [] });
                                }

                            }, function (err) {
                                console.log(err);
                                e.success({ "Pagination": { TotalRecords: 0 }, "TeamAndIndividuals": [] });
                            });
                        }
                    },
                    pageSize: 50,
                    serverPaging: true,
                    serverSorting: true
                },
                rowTemplate: kendo.template($("#recipientListTemplate").html()),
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
                         headerTemplate: "<input type='checkbox' class='k-checkbox'  Id='chk_pAll' ng-click='selectAllRecipient()' style='display:block;'/><label class='k-checkbox-label'for='chk_pAll'></label>",
                         width: "5%"
                     },
                    {
                        title: "Name",
                        field: "Value",
                        width: "50%"
                    }, {
                        title: "Date Of Birth",
                        field: "DateOfBirth",
                        width: "20%"
                    }, {
                        title: "Graduation Year",
                        field: "GraduationYear",
                        width: "20%"
                    }],
            };

            $scope.setInitialStat = function () {
                uncheckAllRecipient();
            };

            $scope.OpenAddRecipientSlider = function () {
                isGridSliser = true;
                global.slideModalShow('#recipientInMessage', '.page-header', 'M');

                $("#recipientTemplateGrid").data("kendoGrid").dataSource.read();


            };

            $scope.selectAllRecipient = function () {
                var len = $scope.recipientList.length;

                if ($('#chk_pAll').prop('checked') == true) {
                    for (var i = 0; i < len; i++) {
                        if (!global.getMatchedCountByProperty($scope.recipientListPush, 'Id', $scope.recipientList[i].Id)) {
                            $scope.recipientListPush.push({ Id: $scope.recipientList[i].Id, Value: $scope.recipientList[i].FullName, index: $scope.recipientList[i].Id.split(":").join('') });
                            $('#recipient' + $scope.recipientList[i].Id.split(":").join('')).prop('checked', true);
                        }
                    }
                }
                else {
                    for (var i = 0; i < len; i++) {

                        angular.forEach($scope.recipientListPush, function (obj, key) {
                            angular.forEach($scope.recipientList, function (dObj, key) {
                                if (obj.Id === dObj.Id) {
                                    var index = global.getMatchedIndexByObject($scope.recipientListPush, 'Id', obj.Id)
                                    if (index >= 0) {
                                        $scope.recipientListPush.splice(index, 1);
                                    }
                                }

                            });
                        });

                        $('#recipient' + $scope.recipientList[i].Id.split(":").join('')).prop('checked', false);
                        $('#recipient' + $scope.recipientList[i].Id.split(":").join('')).removeAttr('checked');
                        //$scope.invitessListPush = [];
                    }
                }
            };


            var uncheckAllRecipient = function () {

                angular.forEach($scope.recipientListPush, function (item, key) {

                    $('#recipient' + item.Id.split(":").join('')).removeAttr('checked');

                });

                $scope.recipientListPush = [];
                $scope.orginalRecipientNameList = [];
            };

            $scope.checkboxChecked = function (item, isTrue) {
                var checkBoxid = item.Id.split(":").join('');
                if (isTrue) {
                    $scope.recipientListPush.push({ Id: item.Id, Value: item.FullName, index: checkBoxid });
                }
                else {
                    var index = global.getMatchedIndexByObject($scope.recipientListPush, 'Id', item.Id)
                    if (index >= 0) {
                        $scope.recipientListPush.splice(index, 1);
                    }
                }
            };

            $scope.removeRecipient = function (item) {
                $scope.recipientIdList = [];
                var index = global.getMatchedIndexByObject($scope.recipientListPush, 'Id', item.Id)
                if (index >= 0) {
                    $scope.recipientListPush.splice(index, 1);
                    $('#recipient' + item.index).prop('checked', false);
                }
                angular.forEach($scope.recipientListPush, function (obj, key) {
                    $scope.recipientIdList.push(obj.Id)
                });
            };



            $scope.saveAllRecipient = function () {
                //add Invitees data in orginal invitees list here//     
                $scope.recipientIdList = [];
                angular.forEach($scope.recipientListPush, function (obj, key) {
                    $scope.recipientIdList.push(obj.Id)
                });
                angular.copy($scope.recipientListPush, $scope.orginalRecipientNameList);
                var configs = {
                    'z-index': '10080'
                };
                setTimeout(function () {
                    global.slideModalShow('#recipientInMessage', '.page-header', 'M', configs);
                }, 500);

            };


            $scope.recipientInMessageCloseBtn = function () {

                angular.copy($scope.orginalRecipientNameList, $scope.recipientListPush);
                var configs = {
                    'z-index': '10080'
                };

                angular.forEach($scope.recipientList, function (item, key) {
                    $('#recipient' + item.Id.split(":").join('')).removeAttr('checked');
                });

                global.slideModalShow('#recipientInMessage', '.page-header', 'M', configs);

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
                    //e.success(data['AGEGROUP']);
                    $scope.ageLevelList = ageGroupList;
                    $scope.AgeGroupId = ($scope.ageLevelList.length > 0) ? $scope.ageLevelList[0].Id : '';
                    //$scope.inviteesAgeGroup = ($scope.ageLevelList.length > 0) ? $scope.ageLevelList[0].Id : '';
                    //$scope.inviteeFilter.AgeGroupIds = ($scope.ageLevelList.length > 0) ? $scope.ageLevelList[0].Id : []; // temporarily disabled
                });

            }; getAgeGroup();

            $scope.searchByRecipientName = function (isDateOfBirth) {
                $scope.isDateOfBirth = isDateOfBirth;
                $("#recipientTemplateGrid").data("kendoGrid").dataSource.read();
            };

            $scope.onReplyOrFwdClick = function (type) {
                if (type === 'R') {
                    $scope.tempMsgState = 'R';
                    checkSignatureSetting('R');
                }
                else if (type === 'F') {
                    $scope.tempMsgState = 'F';
                    $scope._replyMsg.Recipients = [];
                    checkSignatureSetting('F');
                }
            }

            $scope.nextPage = function () {

                if ($scope.pagination['PageNumber'] < $scope.pagination['TotalPages']) {
                    $scope.pagination['PageNumber'] = $scope.pagination['PageNumber'] + 1;
                    if ($scope.tab === 'inbox') {
                        getInboxMsg();
                    }
                    else if ($scope.tab === 'sent') {
                        getSentMsg();
                    }
                    else if ($scope.tab === 'draft') {
                        getDraftMsg();
                    }
                }
            };

            $scope.previousPage = function () {

                if ($scope.pagination['PageNumber'] > 1) {
                    $scope.pagination['PageNumber'] = $scope.pagination['PageNumber'] - 1;
                    if ($scope.tab === 'inbox') {
                        getInboxMsg();
                    }
                    else if ($scope.tab === 'sent') {
                        getSentMsg();
                    }
                    else if ($scope.tab === 'draft') {
                        getDraftMsg();
                    }
                }

            };

            function composeTabClick(apply) {
                $(".thisTab").hide();
                $(".clickhereComposeBox").show();
                $('.current').removeClass('current');
                $(".clickhereCompose").addClass('current');
                $scope._showDetailFlag = false;
                $scope._msgDetail = {};
                $scope._replyMsg = {};
                $scope.resetNewMsg();
                checkSignatureSetting();
                $scope.tempMsgState = '';
                $scope.tab = 'compose';
                $scope.pagination['PageNumber'] = 1;
                resetCheckAllBoxes();
                if (apply) {
                    // $scope.$apply();
                }
            };

            $(".clickhereCompose").click(function () {
                composeTabClick(true);
            });

            $(".clickhereInbox").click(function () {
                $(".thisTab").hide();
                $(".clickhereInboxBox").show();
                $('.current').removeClass('current');
                $(this).addClass('current');
                $scope._showDetailFlag = false;
                $scope._msgDetail = {};
                $scope._replyMsg = {};
                $scope.pagination['PageNumber'] = 1;
                getInboxMsg();
                $scope.tempMsgState = '';
                $scope.tab = 'inbox';
                resetCheckAllBoxes();
                //console.log(location.pathname.split('#').pop());
            });

            $(".clickhereSentMail").click(function () {
                $(".thisTab").hide();
                $(".clickhereSentMailBox").show();
                $('.current').removeClass('current');
                $(this).addClass('current');
                $scope._showDetailFlag = false;
                $scope._msgDetail = {};
                $scope._replyMsg = {};
                $scope.pagination['PageNumber'] = 1;
                getSentMsg();
                $scope.tempMsgState = '';
                $scope.tab = 'sent';
                resetCheckAllBoxes();
            });

            $(".clickhereAllMail").click(function () {
                $(".thisTab").hide();
                $(".clickhereAllMailBox").show();
                $('.current').removeClass('current');
                $(this).addClass('current');
                $scope._showDetailFlag = false;
                $scope._msgDetail = {};
                $scope._replyMsg = {};
                $scope.pagination['PageNumber'] = 1;
                getDraftMsg();
                $scope.tempMsgState = '';
                $scope.tab = 'draft';
                resetCheckAllBoxes();
            });

            $scope.$watch(
                function ($scope) {
                    return $scope.deleteSentIds.length;
                },
                function (newValue) {
                    if (newValue !== $scope._sentMsg.length) {
                        $('#chkSentAll').prop('checked', false);
                    }
                    else if ($scope._sentMsg.length !== 0) {
                        $('#chkSentAll').prop('checked', true);
                    }
                }
            );

            $scope.$watch(
                function ($scope) {
                    return $scope.deleteDraftIds.length;
                },
                function (newValue) {
                    if (newValue !== $scope._draftMsg.length) {
                        $('#chkDraftAll').prop('checked', false);
                    }
                    else if ($scope._draftMsg.length !== 0) {
                        $('#chkDraftAll').prop('checked', true);
                    }
                }
            );

            $scope.$watch(
                function ($scope) {
                    return $scope.deleteInboxIds.length;
                },
                function (newValue) {
                    if (newValue !== $scope._inboxMsg.length) {
                        $('#chkInboxAll').prop('checked', false);
                    }
                    else if ($scope._inboxMsg.length !== 0) {
                        $('#chkInboxAll').prop('checked', true);
                    }
                }
            );


            //Signature section
            var resetSignatureSetting = function () {
                $scope.useSignature = false;
                $scope.setting = {
                    UseSignature: false,
                    Signature: '',
                    OrganizationId: _orgId
                };
            };
            resetSignatureSetting();



            var getSignatureSetting = function () {
                API.get('/Message/GetMessageSignature/' + _orgId).then(function (data) {
                    if (data.Data) {
                        $scope.setting = data.Data;
                        $scope.useSignature = $scope.setting.UseSignature;
                    }
                    else {
                        resetSignatureSetting();
                    }
                });
            };
            getSignatureSetting();

            $scope.openSignatureModal = function () {
                getSignatureSetting();
                global.slideModalShow('#signatureSlider', '.page-header', 'S');
            };

            $scope._saveSignatureSetting = function () {
                API.post('/Message/SaveMessageSignature', JSON.stringify($scope.setting)).then(function (data) {
                    $scope.useSignature = $scope.setting.UseSignature;
                    global.slideModalShow('#signatureSlider', '.page-header', 'S');
                });
            };

            $("#signatureSliderCloseBtn").click(function (e) {
                global.slideModalShow('#signatureSlider', '.page-header', 'S');
            });

            $('#signatureSliderCompExp').click(function () {
                global.slideModalMinMax('#signatureSlider', '.page-header', 'S');
            });

            $scope.recipientInMessageCompExp = function () {
                global.slideModalMinMax('#recipientInMessage', '.page-header', 'M');
            };

            $scope.closeReplyDialog = function () {
                $scope.tempMsgState = '';
                $scope.tempMsgState = '';
            };

            $scope.deleteMessageFromOpenState = function (guidForDelete) {
                if ($scope.tab === 'inbox') {
                    $scope.deleteInboxIds = [];
                    $scope.deleteInboxIds.push(guidForDelete);
                    $scope._deleteInboxMsg();
                    $('.clickhereInbox').trigger('click');
                }
                else if ($scope.tab === 'sent') {
                    $scope.deleteSentIds = [];
                    $scope.deleteSentIds.push(guidForDelete);
                    $scope._deletePrivateMsg('sent');
                    $('.clickhereSentMail').trigger('click');
                }
            };


        }]);

})(angular.module('PlayerModuleSPA'));