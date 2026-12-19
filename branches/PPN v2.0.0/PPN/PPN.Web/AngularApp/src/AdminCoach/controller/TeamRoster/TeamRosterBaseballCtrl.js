
(function (module) {

    // BASEBALL
    module.controller('TeamRosterBaseballCtrl', ['$scope', 'API', 'FileReaderJS', 'inform', '$compile', '$location', 'dialogService', '$rootScope',
        function ($scope, API, FileReaderJS, inform, $compile, $location, dialogService, $rootScope) {

            var path;
            var _seasonTeamId;
            path = $location.search();

            var isMobNTab = window.global.isTabOrMobile;

            if (global.isIOSDevice()) {
                $scope.isIOSDevice = true;
            } else {
                $scope.isIOSDevice = false;
            }

            if (isMobNTab) {
                $scope.isMobNTab = true;
                $scope.tooltipTrigger = 'click';
            }
            else {
                $scope.isMobNTab = false;
                $scope.tooltipTrigger = 'hover';
            }

            if (path !== null && typeof path.seasonTeamId !== 'undefined') {
                _seasonTeamId = path.seasonTeamId;
            }
            var _orgId;
            var isPrintPage = false;

            if (localStorage._OrgId && localStorage._OrgId !== '0') {
                _orgId = localStorage._OrgId;
            }
            else {
                location.assign(baseURL + '/admin-c#/organization?orgid=0');
            }

            var _sportsID = 0;
            if (localStorage._OrgSportsId && localStorage._OrgSportsId !== '0') {
                _sportsID = localStorage._OrgSportsId;
            }

            if (window.location.href.indexOf('teamrosterprint') > -1 || window.location.href.indexOf('teamRosterPrintForCoach') > -1 || window.location.href.indexOf('teamRosterPrintLineup') > -1) {
                isPrintPage = true;
            }

            /************************* Season Team Section *****************************/
            $scope._joinPlayerUrl = '';

            var dummyTeamLogoURL = baseURL + '/Content/images/dummy-team-img.jpg';
            $scope.dummyUserPhoto = baseURL + '/Content/assets/images/ppn/user.jpg';
            $scope.editMode_SeasonTeam = false;
            $scope._rosterPositionList = [];
            $scope._rosterLookup = {};
            $scope._lineupCard = {};
            $scope._substituteCard = [];
            $scope._printLineupCard = [];
            $scope._printSubstituteCard = [];
            $scope._OrgCoachConfigListPrint = [];
            $scope.seasonSponsorsOption = [];

            var mapper = {
                Id: 'Id',
                Value: 'Value'
            };

            $scope._roster = [];
            $scope._orderBy = {
                forAvailablePlayers: 'UserFullName',
                forRoster: 'UserFullName',
                listForAvailablePlayers: [{ Value: 'UserFullName', Label: 'Player Name' }, { Value: 'LastPosition', Label: 'Position' }, { Value: 'LastSeasonTeamName', Label: 'Team' }],
                listForRoster: [{ Value: 'UserFullName', Label: 'Player Name' }, { Value: 'PlayerPosition', Label: 'Position' }, { Value: 'SeasonTeam', Label: 'Team' }]
            };
            //position-wise players in roster
            $scope._rosterPosition = {
                LF: [], CF: [], RF: [], SS: [], B1: [], B2: [], B3: [], EH: [], C: [], DH: [], SP: [], RP: [], SRP: []
            };
            // Unique PlayerIds loaded initially in roster positions 
            //var _oldPlayerIds = {
            //    LF: [], CF: [], RF: [], SS: [], B1: [], B2: [], B3: [], EH: [], C: [], DH: [], SP: [], RP: [], SRP: []
            //};
            var tempPositions = ['LF', 'CF', 'RF', 'SS', 'B1', 'B2', 'B3', 'EH', 'C', 'DH', 'SP', 'RP', 'SRP'];
            //["isTrusted", "item", "from", "clone", "oldIndex", "newIndex"]
            var primaryRuleExceptions = ['EH', 'SP', 'RP', 'SRP'];
            var tempPositionAfterExceptions = global.getArrayNotInArray(tempPositions, primaryRuleExceptions);

            var lineupCount = 13;
            var substituteCount = 4;
            //$scope.rosterSubmitButtonText = 'Submit';
            $scope.rosterSubmitButtonText = 'Approve';

            var isOrgAdmin = false;
            $scope.isOrgAdmin = false;
            try {
                var roleList = JSON.parse(localStorage['_Roles'])['ROLELIST'];
                var currentOrg = global.getMatchedPropertyByProperty(roleList, 'OrganizationId', parseInt(localStorage['_OrgId']), null);
                if (currentOrg['RoleName'] === 'Org_Admin' || currentOrg['RoleName'] === 'Org_Executive') {
                    //$scope.rosterSubmitButtonText = 'Approve';
                    isOrgAdmin = true;
                    $scope.isOrgAdmin = true;
                }
            } catch (e) {
                //console.log('Error regarding user roles.');
            }

            //Pre-defined roster position holders
            $scope._rp = {
                LF: { LF1: [], LF2: [], LF3: [], LF4: [] },
                CF: { CF1: [], CF2: [], CF3: [], CF4: [] },
                RF: { RF1: [], RF2: [], RF3: [], RF4: [] },
                SS: { SS1: [], SS2: [], SS3: [], SS4: [] },
                B1: { B11: [], B12: [], B13: [], B14: [] },
                B2: { B21: [], B22: [], B23: [], B24: [] },
                B3: { B31: [], B32: [], B33: [], B34: [] },
                EH: { EH1: [], EH2: [], EH3: [], EH4: [] },
                C: { C1: [], C2: [], C3: [], C4: [] },
                DH: { DH1: [], DH2: [], DH3: [], DH4: [] },
                SP: { SP1: [], SP2: [], SP3: [], SP4: [], SP5: [] },
                RP: { RP1: [], RP2: [], RP3: [], RP4: [] },
                SRP: { SRP1: [], SRP2: [], SRP3: [], SRP4: [] }
            };

            $scope.toggleEditSeasonTeam = function () {
                $scope.teamLogo2 = $scope.teamLogo;
                $scope.editMode_SeasonTeam = (!$scope.editMode_SeasonTeam);
            };

            function ifExistsInLineupcardList() {

            }

            function displayCoach(title) {
                return;
                var element = $('#' + title);
                $.get(baseURL + '/Components/Organization/PartialViews/' + title + '.html?d=' + (new Date()).getMilliseconds()).success(function (data) {
                    element.html('');
                    element.append(data);
                    $compile(element.contents())($scope);
                    $scope.$apply();
                });
            }

            var mapSponsorList = function () {
                $scope._seasonTeam.SponsorIds = [];
                for (var i = 0; i < $scope._seasonTeam.SeasonSponsorJSON.length; i++) {
                    $scope._seasonTeam.SponsorIds.push($scope._seasonTeam.SeasonSponsorJSON[i].Id);
                }

                var data = global.comapreListWithMapperAndReturnList($scope.seasonSponsorsOption, $scope._seasonTeam.SponsorIds, mapper);

                $scope.seasonSponsorsOption = data;
            };

            //Get all data for this season team
            var getSeasonTeam = function () {
                API.get('/organization/GetSeasonTeamDetails/' + _seasonTeamId, { ShowLoader: true }).then(function (data) {
                    //console.log('GetSeasonTeamDetails');
                    //console.log(data);

                    $scope._rosterPosition = {
                        LF: [], CF: [], RF: [], SS: [], B1: [], B2: [], B3: [], EH: [], C: [], DH: [], SP: [], RP: [], SRP: []
                    };

                    $scope._rp = {
                        LF: { LF1: [], LF2: [], LF3: [], LF4: [] },
                        CF: { CF1: [], CF2: [], CF3: [], CF4: [] },
                        RF: { RF1: [], RF2: [], RF3: [], RF4: [] },
                        SS: { SS1: [], SS2: [], SS3: [], SS4: [] },
                        B1: { B11: [], B12: [], B13: [], B14: [] },
                        B2: { B21: [], B22: [], B23: [], B24: [] },
                        B3: { B31: [], B32: [], B33: [], B34: [] },
                        EH: { EH1: [], EH2: [], EH3: [], EH4: [] },
                        C: { C1: [], C2: [], C3: [], C4: [] },
                        DH: { DH1: [], DH2: [], DH3: [], DH4: [] },
                        SP: { SP1: [], SP2: [], SP3: [], SP4: [] },
                        RP: { RP1: [], RP2: [], RP3: [], RP4: [] },
                        SRP: { SRP1: [], SRP2: [], SRP3: [], SRP4: [] }
                    };

                    initializeLineupCards();

                    $scope._seasonTeam = data.OrgSeasonTeam;
                    if ($scope._seasonTeam.RosterStatus !== undefined && $scope._seasonTeam.RosterStatus !== null) {
                        $scope._seasonTeam.RosterStatus = $scope._seasonTeam.RosterStatus.toLowerCase();
                    }
                    $scope._availablePlayers = data.OrgPlayerConfigList;

                    $scope._teamCoaches = data["OrgCoachConfigList"];
                    
                    $scope._OrgCoachConfigListPrint = data["OrgCoachConfigList"];
                    $scope._coachListForPrint = data["OrgCoachConfigList"];
                    
                    if ($scope._seasonTeam.RosterPhoto != null && $scope._seasonTeam.RosterPhoto != '') {
                        $scope.teamLogo = $scope._seasonTeam.RosterPhoto + '?lastmodified=' + Date.now();
                    }
                    else {
                        $scope.teamLogo = dummyTeamLogoURL;
                    }

                    // Position ShortName if 1B,2B or 3B then change to B1,B2 and B3 for forming a valid array names
                    angular.forEach(data["OrgSportWisePositionList"], function (obj, key) {
                        if ($.inArray(obj.ShortName, ['1B', '2B', '3B']) !== -1) {
                            data["OrgSportWisePositionList"][key]['ShortName'] = 'B' + obj.ShortName.substr(0, 1);
                        }
                    });

                    $scope._rosterPositionList = data["OrgSportWisePositionList"];
                    $scope._roster = data["OrgSeasonRosterPlayerList"];
                    angular.forEach(data["OrgRosterPositionList"], function (obj, key) {
                        if ($.inArray(obj.ShortName, ['1B', '2B', '3B']) !== -1) {
                            obj.ShortName = 'B' + obj.ShortName.substr(0, 1);
                        }
                        if ($.inArray(obj.ShortName, tempPositions) !== -1) {
                            var pos = global.getMatchedPropertyByProperty($scope._rosterPositionList, 'ShortName', obj['ShortName'], null);
                            obj['PositionNumber'] = pos['PositionNumber'];

                            $scope._rosterPosition[obj.ShortName].push(obj);
                            ////_oldPlayerIds[obj.ShortName].push(obj.PlayerId);

                            //Changes
                            $scope._rp[obj.ShortName][obj.ShortName + (obj.PositionPriority + 1).toString()].push(obj);
                        }

                    });

                    setTimeout(function () {
                        angular.forEach($scope._roster, function (obj, key) {
                            $('#player-' + obj.PlayerId).css("background-color", "#F2F2F2");
                        });
                    }, 2000);

                    mapSponsorList();

                    angular.forEach(data['LineUpCardList'], function (obj, key) {
                        if (obj.IsSubstitute) {
                            //$scope._substituteCard['substitute' + obj['LineUpNumber']].push(obj);
                            $scope._substituteCard.push(obj);
                            $scope._printSubstituteCard.push(obj);
                        }
                        else {
                            $scope._lineupCard['hitter' + obj['LineUpNumber']].push(obj);
                            $scope._printLineupCard.push(obj);
                        }
                        setTimeout(function () {
                            $("#rp-" + obj.PositionNumber + "-" + obj.PlayerId).css("border-left", "3px solid #FF8C21");
                        }, 1000);
                    });

                    //Approve,Submit or Disapprove
                    if (isOrgAdmin) {
                        if ($scope._seasonTeam.RosterStatus === 'approved') {
                            $scope.rosterSubmitButtonText = "Approve"; //'Allow Roster Change';
                        }
                        else {
                            $scope.rosterSubmitButtonText = 'Approve';
                        }
                    }

                    if (isPrintPage) {
                        setTimeout(function () {
                            window.print();
                        }, 3000);
                    }

                });
            };

            var loadLookUpList = function (isInit) {
                API.get('/OrganizationLookup/GetOrgSeasonTeamLookUpJSON?orgId=' + _orgId + '&sportsId=' + _sportsID + '&lookupFor=PLAYINGCATEGORY,ORGSPONSER').then(function (data) {
                    //console.log('rosterLookup');
                    //console.log(data);
                    $scope._rosterLookup = data;

                    $scope.seasonSponsorsOption = global.addItemIsCheckedAndReturnList($scope._rosterLookup.ORGSPONSER);

                    if (isInit) {
                        getSeasonTeam();
                    }
                });
            };
            $scope.printOptions = function () {
                $('#printOptionsModal').modal('show');
            };

            $scope._printTeamRoster = function (optionName) {
                if (_seasonTeamId) {
                    window.open(baseURL + '/admin-c#/' + optionName + '?seasonTeamId=' + _seasonTeamId, '_blank');
                    //window.open(baseURL + '/admin-c#/' + optionName, '_blank');
                }
                else {
                    alert('Invalid game event');
                }
            };

            $scope._saveSeasonTeam = function () {
                var isValid = true;

                var saveObj = {
                    SeasonTeamId: _seasonTeamId,
                    SeasonTeamName: $scope._seasonTeam.SeasonTeamName,
                    TeamColor: $scope._seasonTeam.TeamColor,
                    RosterPhoto: $scope._seasonTeam.RosterPhoto,
                    PlayingCategoryId: $scope._seasonTeam.PlayingCategoryId,
                    SponsorList: global.getListWithIdsByCheckIsCheckedTrue($scope.seasonSponsorsOption, mapper),
                    League: $scope._seasonTeam.League,
                    Gender: $scope._seasonTeam.Gender
                };

                if ($scope.teamLogo2.length > 500) {
                    saveObj.RosterPhoto = $scope.teamLogo2.substring($scope.teamLogo2.indexOf('base64') + 7);
                }
                else {
                    saveObj.RosterPhoto = '';
                }

                if ($scope.editMode_SeasonTeam) {
                    if (isValid) {
                        //console.log(saveObj);

                        API.post('/organization/SaveOrganizationSeasonTeam', JSON.stringify(saveObj)).then(function (data) {
                            //mapSponsorList();
                            getSeasonTeam();
                            //if ($scope.croppedImage.length > 500) {
                            //    $scope.teamLogo = $scope.croppedImage;
                            //    $scope.croppedImage = '';
                            //}
                            $scope.editMode_SeasonTeam = false;
                        });
                    }
                }
            };

            var setSponsorOptions = function () {
                $scope.seasonSponsorsOption = {
                    placeholder: "Select sponsors..",
                    dataTextField: "Value",
                    dataValueField: "Id",
                    valuePrimitive: true,
                    autoBind: false,
                    dataSource: {
                        serverFiltering: false,
                        transport: {
                            read: function (e) {
                                //console.log($scope._rosterLookup.ORGSPONSER);


                                e.success($scope._rosterLookup.ORGSPONSER);
                            }
                        }
                    }
                };
            };
            setSponsorOptions();

            // Team logo

            $scope.openImageUploadSlider = function () {
                $scope.img = '';
                $scope.croppedImage = ' ';
                global.slideModalShow('#uploadTeamLogoSlider', '.page-header', 'S');
                $("#fileInputRoster").replaceWith($("#fileInputRoster").val('').clone(true));
                //console.log('teamRosterCtrl.js');
            };

            $scope.uploadTeamLogoSliderCompExp = function () {
                global.slideModalMinMax('#uploadTeamLogoSlider', '.page-header', 'S');
            };

            $scope.uploadTeamLogoSliderCloseBtn = function () {
                global.slideModalShow('#uploadTeamLogoSlider', '.page-header');
                $('#uploadTeamLogoSlider.popupSlide').attr('size', '');
            };


            $scope.img = '';
            $scope.croppedImage = '';
            $scope.uploadImage = function () {

                //if ($scope.croppedImage.length > 500) {
                //    $scope.teamLogo = $scope.croppedImage;
                //    global.slideModalShow('#uploadTeamLogoSlider', '.page-header');
                //    $('#uploadTeamLogoSlider.popupSlide').attr('size', '');
                //}

                if ($scope.croppedImage.length != '') {
                    $scope.teamLogo2 = $scope.croppedImage;
                    global.slideModalShow('#uploadTeamLogoSlider', '.page-header');
                    $('#uploadTeamLogoSlider.popupSlide').attr('size', '');
                }
            };

            //var handleFileSelect = function (evt) {

            //    var file = evt.currentTarget.files[0];

            //    if (window.FileReader) {
            //        var reader = new FileReader();
            //        reader.onload = function (evt) {
            //            $scope.$apply(function ($scope) {
            //                $scope.img = evt.target.result;
            //            });
            //        };
            //        reader.readAsDataURL(file);
            //    }
            //    else {
            //        //For safari and lower browsers
            //        FileReaderJS.convertToBase64String($upload, file, $scope, 'img');
            //    }

            //};

            //angular.element(document.querySelector('#fileInput')).on('change', handleFileSelect);


            $('input[type=file]#fileInputRoster').on('change', function (evt) {
                var file = evt.currentTarget.files[0];

                if (window.FileReader) {
                    var reader = new FileReader();
                    reader.onload = function (evt) {
                        $scope.$apply(function ($scope) {
                            $scope.img = evt.target.result;
                        });
                    };
                    reader.readAsDataURL(file);
                }
                else {
                    //For safari and lower browsers
                    FileReaderJS.convertToBase64String($upload, file, $scope, 'img');
                }
            });

            //$('#teamLogoModel').on('show.bs.modal', function () {
            //    $scope.img = '';
            //    $scope.croppedImage = '';
            //    $scope.$apply();
            //});

            loadLookUpList(true);

            /************************* Coach Section *****************************/

            $scope._orgCoaches = [];
            $scope._coaches = { HC: {}, AC: [], RC: {}, TM: {}, SP: {} };
            $scope._search = { HC: '', AC1: '', AC2: '', RC: '', TM: '', SP: '' };

            function setEmptyCoachTemplate(type) {
                var element = $('#' + type);
                var template = '<div ng-click="_getCoachList(' + "'" + type + "'" + ')"><div class="rost-img-wrapper"><img src="Content/assets/images/adduser.png"> </div></div>';
                element.html('');
                element.append(template);
                $compile(element.contents())($scope);
            };

            //$scope._getCoachList = function (type) {
            //    $scope._orgCoaches = [];
            //    if (_orgId && _orgId !== '0') {
            //        if (type === 'HC' || type === 'RC' || type === 'AC0' || type === 'AC1' || type === 'TM') {
            //            API.get('/Organization/GetOrgCoaches/' + _orgId + '/' + _seasonTeamId + '/0/1/1').then(function (data) {
            //                $scope._orgCoaches = data["OrganizationCoaches"];

            //                //$('#' + type + 'Modal').modal('show');
            //                global.slideModalShow('#' + type + 'Model', '.page-header', 'S');
            //            });
            //        }
            //    }
            //};

            $scope.seasonTeamRoles = [];
            var getSeasonteamRoleList = function (isInit) {
                API.get('/OrganizationLookup/GetOrgSeasonTeamLookUpJSON?orgId=' + _orgId + '&sportsId=' + _sportsID + '&lookupFor=SEASONTEAMROLE').then(function (data) {
                    if (data) {
                        $scope.seasonTeamRoles = data.SEASONTEAMROLE;
                    }
                });
            };

            var initTeamCoach = function () {
                $scope._coach = {
                    CoachId: "",
                    CoachType: ""
                };
            };
            initTeamCoach();

            $scope._getCoachList = function (type) {
                $scope._orgCoaches = [];
                initTeamCoach();
                if (_orgId && _orgId !== '0') {
                    API.get('/Organization/GetOrgCoaches/' + _orgId + '/' + _seasonTeamId + '/0/1/1').then(function (data) {
                        $scope._orgCoaches = data["OrganizationCoaches"];
                        getSeasonteamRoleList();
                        global.slideModalShow('#AddTeamCoachSlider', '.page-header', 'S');
                    });
                }
            };

            $scope._saveCoach = async function (coach) {

                if (coach !== null) {
                    var coachObj = {
                        SeasonTeamId: _seasonTeamId,
                        TeamCoachId: 0,
                        CoachId: coach.CoachId,
                        CoachTitle: coach.CoachType
                    }

                    API.post('/organization/saveseasonteamcoach', JSON.stringify(coachObj)).then(function (data) {
                        $scope._saveRosterWithoutAlert = true;
                        
                        global.slideModalShow('#AddTeamCoachSlider', '.page-header', 'S');
                    });

                    //if ($scope._seasonTeam.RosterStatus === 'approved' || $scope._seasonTeam.RosterStatusShortName === 'P') {
                    //    await $scope._saveRoster('SUBMIT');
                    //}
                    //else {
                    //    await $scope._saveRoster('SAVE');
                    //}

                    await $scope._saveRoster('SAVE');

                    setTimeout(async function () {
                        await getSeasonTeam();
                    }, 4000);
                }
            };

            $scope._deleteCoach = async function (coach) {
                if (confirm('Do you want to delete?')) {
                    API.delete('/organization/DeleteSeasonTeamCoach/' + coach.TeamCoachId).then(function (data) {
                        $scope._saveRosterWithoutAlert = true;
                    });
                }
                //if ($scope._seasonTeam.RosterStatus === 'approved' || $scope._seasonTeam.RosterStatusShortName === 'P') {
                //    await $scope._saveRoster('SUBMIT');
                //}
                //else {
                //    await $scope._saveRoster('SAVE');
                //}
                await $scope._saveRoster('SAVE');

                setTimeout(async function () {
                    await getSeasonTeam();
                }, 4000);
            };

            /*************************** Team Roster Section ********************************/

            $scope.orderByDataSourceForAvailablePlayers = {
                transport: {
                    read: function (e) {
                        e.success($scope._orderBy["listForAvailablePlayers"]);
                    }
                }
            };

            $scope.orderByDataSourceForRoster = {
                transport: {
                    read: function (e) {
                        e.success($scope._orderBy["listForRoster"]);
                    }
                }
            };

            function initializeLineupCards() {
                $scope._lineupCard = {
                    hitter1: [],
                    hitter2: [],
                    hitter3: [],
                    hitter4: [],
                    hitter5: [],
                    hitter6: [],
                    hitter7: [],
                    hitter8: [],
                    hitter9: [],
                    hitter10: [],
                    hitter11: [],
                    hitter12: [],
                    hitter13: []
                };
                //$scope._substituteCard = {
                //    substitute1: [],
                //    substitute2: [],
                //    substitute3: [],
                //    substitute4: []
                //}
                $scope._substituteCard = [];
            }

            function isDuplicateInLineup(playerId) {
                var count = 0;
                for (var i = 0; i < lineupCount; i++) {
                    for (var j = 0; j < $scope._lineupCard['hitter' + (i + 1).toString()].length; j++) {
                        if ($scope._lineupCard['hitter' + (i + 1)][j].PlayerId == playerId) {
                            count++;
                            if (count > 1) {
                                break;
                            }
                        }
                    }
                }
                if (count < 2) {
                    //for (var i = 0; i < substituteCount; i++) {
                    //    for (var j = 0; j < $scope._substituteCard['substitute' + (i + 1)].length; j++) {
                    //        if ($scope._substituteCard['substitute' + (i + 1)][j].PlayerId == playerId) {
                    //            count++;
                    //            if (count > 1) {
                    //                break;
                    //            }
                    //        }
                    //    }
                    //}
                    for (var i = 0; i < $scope._substituteCard.length; i++) {
                        if ($scope._substituteCard[i].PlayerId == playerId) {
                            count++;
                            if (count > 1) {
                                break;
                            }
                        }
                    }
                }

                if (count > 1) {
                    return true;
                }
                else {
                    return false;
                }
            }

            function limitLineupSlot(config) {
                if ($scope._lineupCard[config['Position']].length <= 1) {
                    return false;
                }
                else if ($scope._lineupCard[config['Position']].length === 2 && $scope._lineupCard[config['Position']][0]['IsDesignatedHitter'] === true) {
                    return false;
                }
                else {
                    return true;
                }
            }

            function isDuplicateDesignatedHitter() {
                //console.log($scope._lineupCard);
                var count = 0;
                for (var i = 0; i < lineupCount; i++) {
                    for (var j = 0; j < $scope._lineupCard['hitter' + (i + 1).toString()].length; j++) {
                        if ($scope._lineupCard['hitter' + (i + 1)][j]['IsDesignatedHitter'] === true || $scope._lineupCard['hitter' + (i + 1)][j]['ShortName'] === 'DH') {
                            count++;
                            if (count > 1) {
                                break;
                            }
                        }
                    }
                }
                if (count > 1) {
                    return true;
                }
                else {
                    return false;
                }
            }

            function setPositionAttributes(playerId, toPosition) {
                try {
                    //var player = global.getMatchedPropertyByProperty($scope._rosterPosition[toPosition], 'PlayerId', playerId, null);
                    var playerIndex = global.getMatchedIndexByObject($scope._rosterPosition[toPosition], 'PlayerId', playerId);
                    var positionLookup = global.getMatchedPropertyByProperty($scope._rosterPositionList, 'ShortName', toPosition, null);
                    $scope._rosterPosition[toPosition][playerIndex]['PositionId'] = positionLookup['PositionId'];
                    $scope._rosterPosition[toPosition][playerIndex]['PositionNumber'] = positionLookup['PositionNumber'];
                    $scope._rosterPosition[toPosition][playerIndex]['PositionName'] = positionLookup['PositionName'];
                    $scope._rosterPosition[toPosition][playerIndex]['ShortName'] = positionLookup['ShortName'];
                } catch (e) {
                    console.log(e);
                }
            }

            //Changes
            function setPositionProperties(priority, toPosition) {
                try {
                    var positionLookup = global.getMatchedPropertyByProperty($scope._rosterPositionList, 'ShortName', toPosition, null);
                    $scope._rp[toPosition][toPosition + priority][0]['PositionId'] = positionLookup['PositionId'];
                    $scope._rp[toPosition][toPosition + priority][0]['PositionNumber'] = positionLookup['PositionNumber'];
                    $scope._rp[toPosition][toPosition + priority][0]['PositionName'] = positionLookup['PositionName'];
                    $scope._rp[toPosition][toPosition + priority][0]['ShortName'] = positionLookup['ShortName'];
                } catch (e) {
                    console.log(e);
                }
            }

            function deleteFromLineUp(playerId, pos) {
                pos = global.getMatchedPropertyByProperty($scope._rosterPositionList, 'ShortName', pos, 'PositionNumber');
                var count = 0;
                for (var i = 0; i < lineupCount; i++) {
                    for (var j = 0; j < $scope._lineupCard['hitter' + (i + 1).toString()].length; j++) {
                        if ($scope._lineupCard['hitter' + (i + 1)][j].PlayerId == playerId && $scope._lineupCard['hitter' + (i + 1)][j].PositionNumber == pos) {
                            count++;
                            $scope._lineupCard['hitter' + (i + 1)].splice(j, 1);
                            $scope.$apply();
                            break;
                        }
                    }
                }
                if (count === 0) {
                    //for (var i = 0; i < substituteCount; i++) {
                    //    for (var j = 0; j < $scope._substituteCard['substitute' + (i + 1)].length; j++) {
                    //        if ($scope._substituteCard['substitute' + (i + 1)][j].PlayerId == playerId && $scope._substituteCard['substitute' + (i + 1)][j].PositionNumber == pos) {
                    //            $scope._substituteCard['substitute' + (i + 1)].splice(j, 1);
                    //            $scope.$apply();
                    //            break;
                    //        }
                    //    }
                    //}

                    var indexSubstitute = global.getMatchedIndexByObject($scope._substituteCard, 'PlayerId', playerId);
                    $scope._substituteCard.splice(indexSubstitute, 1);
                    $scope.$apply();

                }
            }

            function removeFromLineUpByPlayerId(playerId) {
                var count = 0;
                for (var i = 0; i < lineupCount; i++) {
                    for (var j = 0; j < $scope._lineupCard['hitter' + (i + 1).toString()].length; j++) {
                        if ($scope._lineupCard['hitter' + (i + 1)][j].PlayerId == playerId) {
                            count++;
                            $scope._lineupCard['hitter' + (i + 1)].splice(j, 1);
                            $scope.$apply();
                            break;
                        }
                    }
                }
                if (count === 0) {
                    //for (var i = 0; i < substituteCount; i++) {
                    //    for (var j = 0; j < $scope._substituteCard['substitute' + (i + 1)].length; j++) {
                    //        if ($scope._substituteCard['substitute' + (i + 1)][j].PlayerId == playerId) {
                    //            $scope._substituteCard['substitute' + (i + 1)].splice(j, 1);
                    //            $scope.$apply();
                    //            break;
                    //        }
                    //    }
                    //}
                    var indexSubstitute = global.getMatchedIndexByObject($scope._substituteCard, 'PlayerId', playerId);
                    $scope._substituteCard.splice(indexSubstitute, 1);
                    $scope.$apply();
                }
            }

            //Baseball primary position rule
            function isAlreadyPrimaryPosition(playerId, pos, evt, pullType) {
                var bool = false;
                var count = 0;

                for (var i = 0; i < tempPositionAfterExceptions.length; i++) {
                    if (tempPositionAfterExceptions[i] !== pos && $scope._rosterPosition[tempPositionAfterExceptions[i]].length > 0) {
                        if ($scope._rosterPosition[tempPositionAfterExceptions[i]][0].PlayerId == playerId) {
                            count++;
                            //console.log(count);
                            if (pullType === 'copy') {
                                bool = true;
                                break;
                            }
                        }
                    }
                }
                return bool;
            }

            /*
            function isPresentInRosterPosition(playerId) {
                var bool = false;
                for (var i = 0; i < tempPositions.length; i++) {
                    for (var j = 0; j < $scope._rosterPosition[tempPositions[i]].length; j++) {
                        if ($scope._rosterPosition[tempPositions[i]][j].PlayerId == playerId) {
                            bool = true;
                            break;
                        }
                    }
                }
                return bool;
            };
            */

            function isPresentInRosterPosition(playerId) {
                var bool = false;
                for (var i = 0; i < tempPositions.length; i++) {
                    for (var j = 1; j <= 4; j++) {
                        if ($scope._rp[tempPositions[i]][tempPositions[i] + j.toString()].length > 0 && $scope._rp[tempPositions[i]][tempPositions[i] + j.toString()][0].PlayerId == playerId) {
                            bool = true;
                            break;
                        }
                    }
                }
                return bool;
            }

            function removeFromRoster(playerId, evt) {
                for (var i = 0; i < $scope._roster.length; i++) {
                    if ($scope._roster[i].PlayerId == playerId) {
                        $scope._roster.splice(i, 1);
                        break;
                    }
                }
                $scope.$apply();
                $("#player-" + playerId).css("background-color", "#FFF");
            }

            //function removeFromAllRosterPositions(playerId) {
            //    for (var i = 0; i < tempPositions.length; i++) {
            //        for (var j = 0; j < $scope._rosterPosition[tempPositions[i]].length; j++) {
            //            if ($scope._rosterPosition[tempPositions[i]][j].PlayerId == playerId) {
            //                $scope._rosterPosition[tempPositions[i]].splice(j, 1);
            //                break;
            //            }
            //        }
            //    }
            //    $scope.$apply();
            //};

            function removeFromAllRosterPositions(playerId) {
                for (var i = 0; i < tempPositions.length; i++) {
                    for (var j = 1; j <= 4; j++) {
                        if ($scope._rp[tempPositions[i]][tempPositions[i] + j.toString()].length > 0 && $scope._rp[tempPositions[i]][tempPositions[i] + j.toString()][0].PlayerId == playerId) {
                            $scope._rp[tempPositions[i]][tempPositions[i] + j.toString()] = [];
                            break;
                        }
                    }
                }
                $scope.$apply();
            }

            function playerRemoveSelf(pos, priority) {
                //$scope._rosterPosition[pos].splice(index, 1);
                //$scope.$apply();
                $scope._rp[pos][pos + priority] = [];
                $scope.$apply();
            }

            function isPrimaryPosition(playerId, pos) {
                var bool = false;
                if ($scope._rosterPosition[pos].length > 0) {
                    if ($scope._rosterPosition[pos][0].PlayerId == playerId) {
                        bool = true;
                    }
                }
                return bool;
            }

            function islimitReachedInRosterPosition(pos) {
                return false;

                var limit = (pos === 'SP') ? 5 : 4;

                if ($scope._rosterPosition[pos].length < limit) {
                    $scope._rosterPositionConfig[pos].group.put = ['pos', 'available'];
                    return false;
                }
                else {
                    $scope._rosterPositionConfig[pos].group.put = false;
                    console.log('Cannot have more than ' + limit + ' players in this position.' + pos);
                    return true;
                }
            }

            function isDuplicateInRoster(playerId) {
                if (global.getMatchedPropertyByProperty($scope._roster, 'PlayerId', playerId, null) === null) {
                    return false;
                }
                else {
                    return true;
                }
            }

            function handleMoveOrCopy(pullType, evt, playerId, toPosition, toPriority) {
                //console.log('handleMoveOrCopy');
                //if (pullType === 'move') {
                //    playerRemoveSelf(evt.oldIndex, $(evt.from).attr('position'));
                //}
                var fromPriority = $(evt.from).attr('priority');
                var fromPosition = $(evt.from).attr('position');
                if (pullType === 'move') {
                    if ($.inArray(toPosition, primaryRuleExceptions) !== -1 && toPosition !== fromPosition) {
                        //Don't remove, just copy
                    }
                    else {
                        playerRemoveSelf(fromPosition, fromPriority);
                    }
                }
                //For both move & copy
                //if (evt.newIndex === 0 || pullType === 'filter') {
                //    setPositionAttributes(playerId, toPosition);
                //}
                if (pullType !== 'filter') {
                    //setPositionAttributes(playerId, toPosition);
                    setPositionProperties(toPriority, toPosition);
                }
            }

            /*
            function getPullTypeInRosterPosition(evt) {
                var itemSource = $(evt.from).attr('ng-sortable');
                if (itemSource.indexOf('_rosterPositionConfig') !== -1 && evt.oldIndex === 0 && evt.newIndex === 0) {
                    return 'move';
                }
                else {
                    return 'copy';
                }
            };
            */

            function getPullTypeInRosterPosition(evt, priority, isSortType) {
                var itemSource = $(evt.from).attr('ng-sortable');
                var fromPriority = $(evt.from).attr('priority');

                if (itemSource.indexOf('_rosterPositionConfig') !== -1 && fromPriority === '1' && priority === '1') {
                    return 'move';
                }
                else if (isSortType) {
                    return 'move';
                }
                else {
                    return 'copy';
                }
            };

            function removeLeftBorderInRosterPostion(positionNumber, playerId) {
                $("#rp-" + positionNumber + "-" + playerId).css("border-left", "none");
            };

            //Handle drag & drop events
            function handleSortPlayer(evt, pos) {
                //All conditions here
            }

            function handleFilterPlayer(evt, pos) {
                try {
                    //console.log('handleFilterPlayer');
                    var playerId = parseInt($(evt.item).attr('playerid'));
                    var priority = $(evt.item).parent().attr('priority');
                    //Changes
                    $scope._rp[pos][pos + priority] = [];
                    $scope.$apply();

                    //evt.item.parentNode.removeChild(evt.item);
                    //playerRemoveSelf(evt.oldIndex, pos);
                    ////_oldPlayerIds[pos].splice(_oldPlayerIds[pos].indexOf(playerId), 1);

                    $('.tooltip').remove();

                    if (!isPresentInRosterPosition(playerId)) {
                        removeFromRoster(playerId, evt);
                    }

                    //Remove from Lineup card
                    deleteFromLineUp(playerId, pos);
                    handleMoveOrCopy('filter', evt, playerId, pos, priority);
                    //islimitReachedInRosterPosition(pos);
                } catch (e) {
                    console.log('Error removing player from roster.');
                    console.log(e);
                }
            }

            /*
            function handleAddPlayer(player, evt, pos) {
                console.log('handleAddPlayer');
                //var isDuplicate = ($.inArray(player.PlayerId, _oldPlayerIds[pos]) !== -1);
                var isDuplicate = (global.getMatchedCountByProperty($scope._rosterPosition[pos], 'PlayerId', player['PlayerId']) > 1);
                var isSelfPrimary = isPrimaryPosition(player.PlayerId, pos);
                var pullType = getPullTypeInRosterPosition(evt);
                var isAlreadyPrimary = isAlreadyPrimaryPosition(player.PlayerId, pos, evt, pullType);
                var isLimitReached = islimitReachedInRosterPosition(pos);
                //console.log('DuplicateRule/PrimaryRule/SelfPrimary: ' + isDuplicate.toString() + '/' + isAlreadyPrimary.toString() + '/' + isSelfPrimary.toString());
                //console.log(pullType);
                if (isLimitReached) {
                    playerRemoveSelf(evt.newIndex, pos);
                }
                else {
                    if (isDuplicate) {                
                        playerRemoveSelf(evt.newIndex, pos);
                        alert('Cannot add duplicate player.');
                    }
                    else {
                        if (isSelfPrimary && pos !== 'SP') {
                            //console.log('selfPrimary');
                            if (isAlreadyPrimary) {
                                playerRemoveSelf(evt.newIndex, pos);
                                alert('Player is already assigned in another primary position.');
                            }
                            else {
                                ////_oldPlayerIds[pos].push(player.PlayerId);
                                if (!isDuplicateInRoster(player.PlayerId)) {
                                    $scope._roster.push(player);
                                    $(evt.item).css("background-color", "#F2F2F2");
                                    $scope.$apply();
                                }
                                handleMoveOrCopy(pullType, evt, player.PlayerId, pos);
                            }
                        }
                        else {
                            ////_oldPlayerIds[pos].push(player.PlayerId);
                            if (!isDuplicateInRoster(player.PlayerId)) {
                                $scope._roster.push(player);
                                $(evt.item).css("background-color", "#F2F2F2");
                                $scope.$apply();
                            }
                            handleMoveOrCopy(pullType, evt, player.PlayerId, pos);
                        }
                    }
                }
            }
            */

            //Changes
            function handleAddPlayer(player, evt, pos, priority) {

                var isPositionOccupied = ($scope._rp[pos][pos + priority].length > 1) ? true : false;
                var isDupleGanger = checkDuplicate(pos, player.PlayerId);
                var isSortType = ($(evt.from).attr('position') == pos); // Check if dragged from self container
                var pullType = getPullTypeInRosterPosition(evt, priority, isSortType); // from & to position is same
                var allowDrop = primaryPositionRule(player.PlayerId, pos, pullType, isSortType);

                if (isPositionOccupied) {
                    $scope._rp[pos][pos + priority].splice(evt.newIndex, 1);
                    $scope.$apply();
                    //alert('Position is already occupied.');
                }
                else if (isDupleGanger && !isSortType) {
                    $scope._rp[pos][pos + priority].splice(0, 1);
                    $scope.$apply();
                    alert('Cannot add duplicate player.');
                }
                else {
                    if (priority === '1' && ($.inArray(pos, tempPositionAfterExceptions) !== -1)) {
                        if (allowDrop) {

                            if (!isDuplicateInRoster(player.PlayerId)) {
                                //console.log('bgcolor');
                                $scope._roster.push(player);
                                $(evt.item).css("background-color", "#F2F2F2");
                                $scope.$apply();
                            }

                            //Remove old position for move OR If From and To positions are same
                            //if (pullType === 'move' || isSortType) {
                            //    var oldPosition = $(evt.from).attr('position');
                            //    var oldPriority = $(evt.from).attr('priority');
                            //    $scope._rp[oldPosition][oldPosition + oldPriority].splice(0, 1);
                            //    $scope.$apply();
                            //}

                            //setPositionProperties(priority, pos);

                            handleMoveOrCopy(pullType, evt, player.PlayerId, pos, priority);

                            //console.log('entry succesful..');
                        }
                        else {
                            $scope._rp[pos][pos + priority].splice(0, 1);
                            $scope.$apply();
                            alert('Player is already assigned in another primary position.');
                        }
                    }
                    else {
                        if (!isDuplicateInRoster(player.PlayerId)) {
                            $scope._roster.push(player);
                            $(evt.item).css("background-color", "#F2F2F2");
                            $scope.$apply();
                        }

                        //Remove old position for move OR If From and To positions are same
                        //if (pullType === 'move' || isSortType) {
                        //    var oldPosition = $(evt.from).attr('position');
                        //    var oldPriority = $(evt.from).attr('priority');
                        //    $scope._rp[oldPosition][oldPosition + oldPriority].splice(0, 1);
                        //    $scope.$apply();
                        //}

                        //setPositionProperties(priority, pos);
                        handleMoveOrCopy(pullType, evt, player.PlayerId, pos, priority);

                        //console.log('entry succesful');
                    }
                }

            }

            function handleRemovePlayer(evt, pos) {
                islimitReachedInRosterPosition(pos);
            }

            function handleAddLineUpCard(evt, config) {
                var isDuplicate = isDuplicateInLineup(config['Player']['PlayerId']);

                //if (evt.oldIndex !== 0 && config['FromPosition'] !== 'SP' && config['FromPosition'] !== 'DH') {
                //if (config['FromPosition'] === 'RP' || config['FromPosition'] === 'SRP') {
                //    $scope._lineupCard[config['Position']].splice(evt.newIndex, 1);
                //    $scope.$apply();
                //    alert('Cannot add players from these positions.');
                //}
                if (config["FromPriority"] !== "1" && config['FromPosition'] !== 'SP' && config['FromPosition'] !== 'RP' && config['FromPosition'] !== 'SRP') {
                    $scope._lineupCard[config['Position']].splice(evt.newIndex, 1);
                    $scope.$apply();
                    alert('Only players assigned to a starting position are allowed on the lineup card.');
                }
                else if (isDuplicate) {
                    $scope._lineupCard[config['Position']].splice(evt.newIndex, 1);
                    $scope.$apply();
                    alert('Cannot add duplicate player in the Line up card.');
                }
                else if (limitLineupSlot(config)) {
                    $scope._lineupCard[config['Position']].splice(evt.newIndex, 1);
                    $scope.$apply();
                    //alert('here');
                    alert('Cannot add more than ' + $scope._lineupCard[config['Position']].length + ' player(s) in this slot.');
                }
                else if (isDuplicateDesignatedHitter()) {
                    $scope._lineupCard[config['Position']].splice(evt.newIndex, 1);
                    $scope.$apply();
                    alert('Cannot add more than 1 designated hitter in the lineup.');
                }
                else {
                    if (config['FromPosition'] === 'DH') {
                        $scope._lineupCard[config['Position']][0]['IsDesignatedHitter'] = true;
                        $scope.$apply();
                    }
                    if ($scope._lineupCard[config['Position']].length === 2) {
                        $scope._lineupCard[config['Position']][1]['DesignatedHitterId'] = $scope._lineupCard[config['Position']][0]['PlayerId'];
                        $scope.$apply();
                    }
                    $(evt.item).css("border-left", "3px solid #FF8C21");
                }
            }

            function handleAddSubstituteCard(evt, config) {
                //console.log('handleAddSubstituteCard');
                var isDuplicate = isDuplicateInLineup(config['Player']['PlayerId']);

                //if (evt.oldIndex !== 0) {
                //    $scope._substituteCard[config['Position']].splice(evt.newIndex, 1);
                //    $scope.$apply();
                //    alert('Only players assigned to a starting position are allowed on the lineup card.');
                //}
                if (isDuplicate) {
                    //$scope._substituteCard[config['Position']].splice(evt.newIndex, 1);
                    $scope._substituteCard.splice(evt.newIndex, 1);
                    $scope.$apply();
                    alert('Cannot add duplicate player in the Line up card.');
                }
                //else if ($scope._substituteCard[config['Position']].length > 1) {
                //    $scope._substituteCard[config['Position']].splice(evt.newIndex, 1);
                //    $scope.$apply();
                //    alert('Cannot add more than 1 player in this slot.');
                //}
                else if (config['FromPosition'] === 'DH') {
                    //$scope._substituteCard[config['Position']].splice(evt.newIndex, 1);
                    $scope._substituteCard.splice(evt.newIndex, 1);
                    $scope.$apply();
                    alert('Cannot add a designated hitter in the substitute lineup.');
                }
                else {
                    //$scope._substituteCard[config['Position']][evt.newIndex].LineUpNumber = config['LineupNumber'];
                    $scope._substituteCard[evt.newIndex].LineUpNumber = evt.newIndex + 1;
                    $(evt.item).css("border-left", "3px solid #FF8C21");
                }
            }

            function handleFilterLineupCard(evt, config) {
                //console.log('handleFilterLineupCard');
                evt.item.parentNode.removeChild(evt.item);
                $('.tooltip').remove();
                $scope._lineupCard[config['Position']][evt.oldIndex]['DesignatedHitterId'] = 0;
                $scope._lineupCard[config['Position']].splice(evt.oldIndex, 1);
                if ($scope._lineupCard[config['Position']].length === 1 && !$scope._lineupCard[config['Position']][0]['IsDesignatedHitter']) {
                    $scope._lineupCard[config['Position']].splice(0, 1);
                }
                $scope.$apply();
                removeLeftBorderInRosterPostion(config['Player']['PositionNumber'], config['Player']['PlayerId']);
            }

            function handleFilterSubstituteCard(evt, config) {
                //console.log('handleFilterSubstituteCard');
                //var playerId = parseInt($(evt.item).attr('playerid'));
                evt.item.parentNode.removeChild(evt.item);
                $('.tooltip').remove();
                //$scope._substituteCard[config['Position']].splice(evt.oldIndex, 1);
                $scope._substituteCard.splice(evt.oldIndex, 1);
                $scope.$apply();
                removeLeftBorderInRosterPostion(config['Player']['PositionNumber'], config['Player']['PlayerId']);
            }

            //Changes
            function rosterPositionTemplateGenerator(config) {
                var template = '<div class="playerDataHolder">' +
                    '<h5>L F</h5><ul ng-sortable="_rosterPositionConfig(\"' + config['Position'] + '\")" position="LF">' +
                    '<li ng-repeat="p in _rosterPosition.LF track by $index" id="rp-{{p.PositionNumber}}-{{p.PlayerId}}" playerid="{{p.PlayerId}}" bs-tooltip="_tooltip(p)">' +
                    '<div class="playerHolder profile-player-box {{$index==0?\'importantPlayer\':\'\'}} clearfix">' +
                    '<div class="pull-left">#{{p.JerseyNumber}} {{p.DisplayName}}</div>' +
                    '<i class="fa fa-times js-remove"></i>' +
                    '<div class="clearfix"></div></div></li></ul></div><div class="pinHolder"></div><div class="pinTip"><i class="fa fa-caret-down"></i></div>';

                $('.' + config.PositionClass).html('').append(template);
                $compile($('.' + config.PositionClass).contents())($scope);
            }

            //Changes
            function checkDuplicate(pos, playerId) {
                var doopleGangerCount = 0;
                var hasDoopleGanger = false;
                for (var i = 1; i <= 4; i++) {
                    if ($scope._rp[pos][pos + i.toString()].length > 0 && $scope._rp[pos][pos + i.toString()][0].PlayerId === playerId) {
                        doopleGangerCount += 1;
                        if (doopleGangerCount > 1) {
                            hasDoopleGanger = true;
                            break;
                        }
                    }
                }
                return hasDoopleGanger;
            };

            //Changes
            function primaryPositionRule(playerId, pos, pullType, isSortType) {
                var allowDrop = true;
                var p = tempPositionAfterExceptions;
                for (var i = 0; i < p.length; i++) {
                    if (p[i] !== pos && $scope._rp[p[i]][p[i] + '1'].length > 0 && $scope._rp[p[i]][p[i] + '1'][0].PlayerId === playerId) {
                        if (pullType === 'copy' || isSortType === true) {
                            allowDrop = false;
                            break;
                        }
                    }
                }
                return allowDrop;
            };

            function configureSortableList() {

                //Available players list configurations
                $scope._availablePlayerConfig = {
                    group: { name: 'available', pull: 'clone', put: false },
                    animation: 150,
                    sort: false
                };

                //RosterList configurations
                $scope._rosterConfig = {
                    group: { name: 'roster', pull: false, put: false },
                    animation: 150,
                    sort: false,
                    filter: '.js-remove',
                    onFilter: function (evt) {
                        try {
                            evt.item.parentNode.removeChild(evt.item);
                            $('.tooltip').remove();
                            var playerId = parseInt($(evt.item).attr('playerid'));
                            removeFromRoster(playerId, evt);
                            removeFromAllRosterPositions(playerId);
                            removeFromLineUpByPlayerId(playerId);
                        } catch (e) {
                            console.log('Error removing player from roster.');
                        }
                    }
                };

                //Hitter lineup configurations
                $scope._hitterConfig = function (lineupNumber) {
                    var configuration =
                    {
                        group: { name: 'hitter', pull: true, put: ['pos', 'hitter', 'substitute'] },
                        animation: 150,
                        sort: false,
                        filter: '.js-remove',
                        onFilter: function (evt, item) {
                            var config = {
                                Position: 'hitter' + $(evt.from).attr('position'),
                                Player: item
                            }
                            handleFilterLineupCard(evt, config);
                        },
                        onAdd: function (item, evt) {
                            //console.log('onAddHitter');
                            var config = {
                                Player: item,
                                Position: 'hitter' + lineupNumber,
                                LineupNumber: lineupNumber,
                                FromPosition: $(evt.from).attr('position'),
                                FromPriority: $(evt.from).attr('priority')
                            };
                            //console.log(config);
                            handleAddLineUpCard(evt, config);
                        }
                    };
                    return configuration;
                };

                //Substitute configurations
                //$scope._substituteConfig = function (lineupNumber) {
                //    var configuration =
                //    {
                //        group: { name: 'substitute', pull: true, put: ['pos', 'hitter', 'substitute'] },
                //        animation: 150,
                //        sort: false,
                //        filter: '.js-remove',
                //        onFilter: function (evt, item) {
                //            var config = {
                //                Position: 'substitute' + $(evt.from).attr('position'),
                //                Player: item
                //            }
                //            handleFilterSubstituteCard(evt, config);
                //        },
                //        onAdd: function (item, evt) {
                //            var config = {
                //                Player: item,
                //                Position: 'substitute' + lineupNumber,
                //                LineupNumber: lineupNumber,
                //                FromPosition: $(evt.from).attr('position')
                //            }
                //            handleAddSubstituteCard(evt, config);
                //        }
                //    };
                //    return configuration;
                //}

                $scope._substituteConfig = {
                    group: { name: 'substitute', pull: true, put: ['pos', 'hitter'] },
                    animation: 150,
                    sort: true,
                    filter: '.js-remove',
                    onFilter: function (evt, item) {
                        var config = {
                            Player: item
                        }
                        handleFilterSubstituteCard(evt, config);
                    },
                    onAdd: function (item, evt) {
                        var config = {
                            Player: item,
                            FromPosition: $(evt.from).attr('position')
                        }
                        handleAddSubstituteCard(evt, config);
                    }
                };

                //Roster position configurations
                $scope._rosterPositionConfig = function (pos, priority) {
                    var configuration =
                    {
                        group: { name: 'pos', pull: 'clone', put: ['pos', 'available'] },
                        animation: 150,
                        filter: '.js-remove',
                        onFilter: function (evt) {
                            handleFilterPlayer(evt, pos);
                        },
                        onAdd: function (item, evt) {
                            handleAddPlayer(item, evt, pos, priority);
                        },
                        sort: false,
                        onRemove: function (evt) {
                            handleRemovePlayer(evt, pos);
                        },
                        onStart: function (e) {
                            $('.tooltip').hide();
                        }
                    };
                    return configuration;
                };
            }

            // Default configs
            configureSortableList();

            // Same as TeamRosterApproval page for disapprove
            var _saveRosterStatus = function (status) {

                // Revert back to saved state from approved state
                if (isOrgAdmin === true) {
                    status = 'S';
                    var saveObj = {
                        SeasonTeamId: _seasonTeamId,
                        RosterStatus: status,
                        Notes: "",
                        Notify: false
                    };

                    API.post('/organization/TeamRosterApprovalUpdate', JSON.stringify(saveObj)).then(function (data) {
                        $scope.rosterSubmitButtonText = 'Approve';
                        $scope._seasonTeam.RosterStatus = 'saved';
                        //getSeasonTeam();
                    });
                }
            }

            //Save Roster section (roster position, lineups)
            $scope._saveRosterWithoutAlert = false;

            $scope._saveRoster = function (type) {
                //console.log(JSON.stringify($scope._rp));

                if (type !== 'SAVE' && type !== 'SUBMIT') {
                    return;
                }

                //Condition for revert "approve" state to "save"
                if (type === 'SUBMIT' && isOrgAdmin && $scope._seasonTeam.RosterStatus === 'approved') {
                    //if (confirm("Are you sure you want to allow roster change ?")) { _saveRosterStatus('S'); }
                    //return;
                }
                var saveObj = {
                    SeasonTeamId: _seasonTeamId,
                    RosterStatusType: type,
                    RosterPositions: [],
                    LineUpCards: [],
                    Notify: false
                };

                for (var i = 0; i < tempPositions.length; i++) {
                    for (var j = 1; j <= 4; j++) {
                        if ($scope._rp[tempPositions[i]][tempPositions[i] + j.toString()].length === 1) {
                            saveObj.RosterPositions.push(
                                {
                                    PlayerId: $scope._rp[tempPositions[i]][tempPositions[i] + j.toString()][0].PlayerId,
                                    PositionId: global.getMatchedPropertyByProperty($scope._rosterPositionList, 'ShortName', tempPositions[i], 'PositionId'),
                                    PriorityId: (j - 1)
                                }
                            );
                        }
                    }
                }

                for (var i = 0; i < lineupCount; i++) {
                    angular.forEach($scope._lineupCard['hitter' + (i + 1).toString()], function (obj, key) {
                        saveObj.LineUpCards.push(
                            {
                                PlayerId: obj.PlayerId,
                                LineUpNumber: i + 1,
                                IsDesignatedHitter: (obj['IsDesignatedHitter'] !== undefined) ? obj['IsDesignatedHitter'] : false,
                                DesignatedHitterId: (obj['DesignatedHitterId'] !== undefined) ? obj['DesignatedHitterId'] : 0,
                                IsSubstitute: false,
                                PositionId: (obj.PositionId !== undefined) ? obj.PositionId : '1'
                            }
                        );
                    });
                }
                //for (var i = 0; i < substituteCount; i++) {
                //    angular.forEach($scope._substituteCard['substitute' + (i + 1)], function (obj, key) {
                //        saveObj.LineUpCards.push(
                //            {
                //                PlayerId: obj.PlayerId,
                //                LineUpNumber: i + 1,
                //                IsDesignatedHitter: false,
                //                DesignatedHitterId: 0,
                //                IsSubstitute: true,
                //                PositionId: (obj.PositionId !== undefined) ? obj.PositionId : '1'
                //            }
                //        );
                //    });
                //}

                angular.forEach($scope._substituteCard, function (obj, key) {
                    saveObj.LineUpCards.push(
                        {
                            PlayerId: obj.PlayerId,
                            LineUpNumber: key + 1,
                            IsDesignatedHitter: false,
                            DesignatedHitterId: 0,
                            IsSubstitute: true,
                            PositionId: (obj.PositionId !== undefined) ? obj.PositionId : '1'
                        }
                    );
                });

                var rosterSize = $scope._roster.length;
                var maxSize = $scope._seasonTeam.MaxRosterSize;
                var minSize = $scope._seasonTeam.MinRosterSize;

                var callSaveRosterApi = function () {
                    //console.log('saveRoster');
                    //console.log(saveObj);
                    API.post('/organization/SaveSeasonTeamRoster', JSON.stringify(saveObj)).then(function (data) {
                        $scope._saveRosterWithoutAlert = false;
                        getSeasonTeam();
                    });
                };

                var checkNotifyCase = function () {

                    if (type === 'SUBMIT') {
                        dialogService.showDialog('Notification confirmation', 'Do you want to notify the assigned coaches and players about this team roster?')
                            .then(function () {
                                saveObj.Notify = true;
                                callSaveRosterApi();
                            }, function () {
                                saveObj.Notify = false;
                                callSaveRosterApi();
                            });
                    }
                    else {
                        callSaveRosterApi();
                    }
                };

                if (rosterSize >= minSize && rosterSize <= maxSize) {
                    checkNotifyCase();
                }
                else {
                    if (!$scope._saveRosterWithoutAlert) {
                        if (confirm("Roster size does not lie between " + minSize + "(min size) & " + maxSize + "(max size). Are you sure you want to save?")) {
                            checkNotifyCase();
                        }
                    }

                }
            };

            // Tooltip templates
            //roster position
            $scope._tooltip = function (player) {

                if (player['PlayerPosition'] === undefined || player['PlayerPosition'] === null || player['PlayerPosition'].length === 0) {
                    player['PlayerPosition'] = 'N/A';
                }
                if (player['PlayerHitterType'] === undefined || player['PlayerHitterType'] === null || player['PlayerHitterType'].length === 0) {
                    player['PlayerHitterType'] = 'N/A';
                }
                var hits = '', throws = '';
                if (player['DominantJSON'] === undefined || player['DominantJSON'] === null || player['DominantJSON'].length === 0) {
                    hits = 'R';
                    throws = 'R';
                }
                else {
                    angular.forEach(player['DominantJSON'], function (obj, key) {
                        if (obj['DominantPlaceName'] == 'Bats') {
                            hits = obj['DominantType'];
                        }
                        else if (obj['DominantPlaceName'] == 'Throws') {
                            throws = obj['DominantType'];
                        }
                    });
                }
                if (player['GraduationYear'] === undefined || player['GraduationYear'] === null || player['GraduationYear'].length === 0) {
                    player['GraduationYear'] = 'N/A';
                }
                if (!player['PlayerAge']) {
                    player['PlayerAge'] = 'N/A';
                }
                var dob = '';
                if (player['Dob']) {
                    dob = ' (' + player['Dob'] + ')';
                }
                else {
                    player['Dob'] = '';
                }

                var img = (player["UserProfileImage"] === '' || player["UserProfileImage"] === null) ? (baseURL + '/Content/assets/images/ppn/user.jpg') : player["UserProfileImage"];

                var template = '<div class="tooltip-wrap clearfix"><div class="pull-left toltip-tauko"><img class="img-thumbnail" src="' + img +
                    '" alt="" /></div><div class="pull-left toltip-jiu"><span class="tip-span"><b>' + player['UserFullName'] +
                    '</b></span><span class="tip-span">Positions: ' + player['PlayerPosition'] + '</span><span class="tip-span">Hits: ' + hits +
                    '</span><span class="tip-span"> Throws: ' + throws + '</span><span class="tip-span">Hitter Type: ' + player['PlayerHitterType'] +
                    '</span><span class="tip-span"> Graduation: ' + player['GraduationYear'] + '</span><span class="tip-span"> Age: ' + player['PlayerAge'] + ' yrs' + dob + '</span></div></div>';

                return {
                    title: template,
                    checked: true
                };
            };

            //available player
            $scope._tooltipA = function (player) {
                //console.log(player);
                if (!player['PlayerPosition']) {
                    player['PlayerPosition'] = 'N/A';
                }
                if (!player['PlayerHitterType']) {
                    player['PlayerHitterType'] = 'N/A';
                }
                var hits = '', throws = '';
                if (!player['DominantJSON']) {
                    hits = 'R';
                    throws = 'R';
                }
                else {
                    angular.forEach(player['DominantJSON'], function (obj, key) {
                        if (obj['DominantPlaceName'] == 'Bats') {
                            hits = obj['DominantType'];
                        }
                        else if (obj['DominantPlaceName'] == 'Throws') {
                            throws = obj['DominantType'];
                        }
                    });
                }

                if (!player['GraduationYear']) {
                    player['GraduationYear'] = 'N/A';
                }
                if (!player['PlayerAge']) {
                    player['PlayerAge'] = 'N/A';
                }
                var dob = '';
                if (player['Dob']) {
                    dob = ' (' + player['Dob'] + ')';
                }
                else {
                    player['Dob'] = '';
                }

                return {
                    title: 'Positions: ' + player['PlayerPosition'] + '<br/>Hits: ' + hits + '<br/>Throws: ' + throws + '<br/>Hitter Type: ' +
                        player['PlayerHitterType'] + '<br/>Graduation: ' + player['GraduationYear'] + '<br/>Age: ' + player['PlayerAge'] + ' yrs' +
                        dob,
                    checked: true
                };
            };

            //team roster list
            $scope._tooltipR = function (player) {
                //console.log(player);
                if (!player['PlayerPosition']) {
                    player['PlayerPosition'] = 'N/A';
                }
                if (!player['PlayerHitterType']) {
                    player['PlayerHitterType'] = 'N/A';
                }
                var hits = '', throws = '';
                if (player['DominantJSON'] === undefined || player['DominantJSON'] === null || player['DominantJSON'].length === 0) {
                    hits = 'R';
                    throws = 'R';
                }
                else {
                    angular.forEach(player['DominantJSON'], function (obj, key) {
                        if (obj['DominantPlaceName'] == 'Bats') {
                            hits = obj['DominantType'];
                        }
                        else if (obj['DominantPlaceName'] == 'Throws') {
                            throws = obj['DominantType'];
                        }
                    });
                }

                if (!player['GraduationYear']) {
                    player['GraduationYear'] = 'N/A';
                }
                if (!player['PlayerAge']) {
                    player['PlayerAge'] = 'N/A';
                }
                var dob = '';
                if (player['Dob']) {
                    dob = ' (' + player['Dob'] + ')';
                }
                else {
                    player['Dob'] = '';
                }

                return {
                    title: 'Positions: ' + player['PlayerPosition'] + '<br/>Hits: ' + hits + '<br/>Throws: ' + throws + '<br/>Hitter Type: ' +
                        player['PlayerHitterType'] + '<br/>Graduation: ' + player['GraduationYear'] + '<br/>Age: ' + player['PlayerAge'] + ' yrs' +
                        dob,
                    checked: true
                };
            };

            $scope.tooltipContentA = function (player) {
                return $scope._tooltipA(player).title;
            };

            $scope.tooltipContent = function (player) {
                return $scope._tooltip(player).title;
            };

            $scope._rosterStatusHistoryList = [];
            $scope.rosterStatusHistory = function () {
                if ($scope._seasonTeam.RosterStatus == 'approved' || $scope._seasonTeam.RosterStatus == 'rejected') {
                    API.get('/organization/GetRosterApprovalNotes/' + _seasonTeamId).then(function (data) {
                        //alert(JSON.stringify(data));
                        $scope._rosterStatusHistoryList = [];
                        $scope._rosterStatusHistoryList = data;
                        $('#RosterStatusHistoryModal').modal('show');
                    });
                }
            };

            $scope.printTeamRoster = function () {

                ///   window.open(baseURL + '/Organization/TeamRosterPrint/' + _seasonTeamId, '_blank');

                window.open(baseURL + '/admin-c#/teamrosterprint?seasonTeamId=' + _seasonTeamId, '_blank');
            };

            $scope.goToRegisterPage = function (item) {
                var url = baseURL + '/account/#/register' + '?teamcode=' + item.TeamCode + '&type=' + 'pl';
                $scope._joinPlayerUrl = url;
                global.slideModalShow('#TeamRosterRegisterUrlCopySlider', '.page-header', 'M');
            };
            $scope.TeamRosterRegisterUrlCopySliderCloseBtn = function () {
                global.slideModalShow('#TeamRosterRegisterUrlCopySlider', '.page-header', 'S');
                $('#TeamRosterRegisterUrlCopySlider.popupSlide').attr('size', '');
            };
            $scope.TeamRosterRegisterUrlCopySliderCompExp = function () {
                global.slideModalMinMax('#TeamRosterRegisterUrlCopySlider', '.page-header', 'S');
            };

            //for slider

            $("#teamRosterEditBtn").click(function (e) {
                setTimeout(function () {
                    global.slideModalShow('#teamRosterEdit', '.page-header');
                }, 10);
            });

            $("#teamRosterEditCloseBtn").click(function (e) {
                setTimeout(function () {

                    global.slideModalShow('#teamRosterEdit', '.page-header');
                    $('#teamRosterEdit.popupSlide').removeAttr('size');

                }, 10);
            });

            $('#teamRosterEditCompExp').click(function () {
                global.slideModalMinMax('#teamRosterEdit', '.page-header');
            });

            // window resize handler
            global.sliderResize();
        }]);

})(angular.module('AdminCoachModuleSPA'));