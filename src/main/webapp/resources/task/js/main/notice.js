const noticeListUrl = '/notice/list/data';
const formTargetId = "#mainNoticeForm";
const listTargetId = "#noticeList";
const notice = {
    init: function () {
        this.list();
    },

    decodeEntities: function (str) {
        if (!str) return '';
        let current = String(str);
        const textarea = document.createElement('textarea');
        for (let i = 0; i < 3; i++) {
            textarea.innerHTML = current;
            const decoded = textarea.value;
            if (decoded === current) break;
            current = decoded;
        }
        return current;
    },

    extractTextSummary: function (obj) {
        if (obj['SUMMARY']) {
            return this.decodeEntities(String(obj['SUMMARY'])).replace(/\s+/g, ' ').trim();
        }
        if (!obj['CONTENTS']) {
            return '';
        }
        const withoutTags = String(obj['CONTENTS'])
            .replace(/<style[^>]*>[\s\S]*?<\/style>/gi, ' ')
            .replace(/<script[^>]*>[\s\S]*?<\/script>/gi, ' ')
            .replace(/<[^>]+>/g, ' ');
        return this.decodeEntities(withoutTags).replace(/\s+/g, ' ').trim();
    },

    buildThumbnail: function (obj, idx) {
        if (obj['THUMBNAIL_IMG_PATH'] && typeof window.getImgTagStr === 'function') {
            try {
                const $img = $(window.getImgTagStr(obj['THUMBNAIL_IMG_PATH']));
                if ($img && $img.length > 0) {
                    return $img;
                }
            } catch (e) {
                // 헬퍼 실패 시 기본 썸네일로 폴백
            }
        }

        const seed = (obj['ID'] || 0) + '_' + idx;
        return $('<img>', {
            src: 'https://picsum.photos/400/250?random=' + encodeURIComponent(seed),
            alt: '공지사항'
        });
    },

    buildNoticeCard: function (obj, idx) {
        const $copyNode = $('<article class="card"></article>');
        const title = this.decodeEntities(obj['TITLE'] || '');
        const contents = this.extractTextSummary(obj) || '공지 내용이 없습니다.';
        const regName = this.decodeEntities(obj['NICKNAME'] || '운영자');
        const views = Number(obj['VIEW_CNT'] || 0).toLocaleString();
        const comments = Number(obj['COMMENT_CNT'] || 0).toLocaleString();
        const regDate = obj['REG_DATE'] || '';
        const viewUrl = window.getNoticeViewUrl(obj['ID']);

        const $body = $('<div class="card-body"></div>');
        const $main = $('<div class="card-main"></div>');
        const $title = $('<h3></h3>').text(title);
        const $contents = $('<p class="contents"></p>').text(contents);
        $main.append($title, $contents);

        const metaParts = [
            `👤 ${regName}`,
            `👀 ${views}`,
            `💬 ${comments}`,
            regDate
        ].filter(Boolean);
        const $meta = $('<div class="meta"></div>').text(metaParts.join(' · '));

        $body.append($main, $meta);
        $copyNode.append($body);

        const $thumbWrap = $('<div class="card-thumb"></div>');
        $thumbWrap.append(this.buildThumbnail(obj, idx));
        $copyNode.append($thumbWrap);

        $copyNode.data(obj);
        $copyNode.css('cursor', 'pointer').on('click', function () {
            if (viewUrl) {
                location.href = viewUrl;
            }
        });
        return $copyNode;
    },

    list: function () {
        const noticeObj = this;
        comm.paging.getList(formTargetId, noticeListUrl, function (data) {
            if (data.code == '0000' && (data.list && data.list.length > 0)) {
                const $target = $(listTargetId);
                $target.empty();

                data.list.forEach(function (obj, idx) {
                    $target.append(noticeObj.buildNoticeCard(obj, idx));
                });

                $target.parents('.notice_wrap').show();
            }
        }, 1, 6);
    }
};