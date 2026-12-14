"""Add SinavDerslikOgrenci table

Revision ID: adbce3fafacb
Revises: 
Create Date: 2026-09-03 20:04:04.705953

"""
from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa


# revision identifiers, used by Alembic.
revision: str = 'adbce3fafacb'
down_revision: Union[str, Sequence[str], None] = None
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    """Upgrade schema."""
    # Sütun tipleri ve CASCADE kuralları mevcut SQL Server şemasıyla aynı olmalı:
    # DerslikKodu NVARCHAR olduğu için VARCHAR bir sütun ona yabancı anahtar olamaz.
    op.create_table(
        'SinavDerslikOgrenci',
        sa.Column('SinavID', sa.Integer(), nullable=False),
        sa.Column('DerslikKodu', sa.NVARCHAR(length=20), nullable=False),
        sa.Column('OgrenciNo', sa.Integer(), nullable=False),
        sa.ForeignKeyConstraint(
            ['SinavID'], ['Sinav.SinavID'],
            name='FK_SinavDerslikOgrenci_Sinav', ondelete='CASCADE'),
        sa.ForeignKeyConstraint(
            ['DerslikKodu'], ['Derslik.DerslikKodu'],
            name='FK_SinavDerslikOgrenci_Derslik', ondelete='CASCADE'),
        sa.ForeignKeyConstraint(
            ['OgrenciNo'], ['Ogrenci.OgrenciNo'],
            name='FK_SinavDerslikOgrenci_Ogrenci', ondelete='CASCADE'),
        sa.PrimaryKeyConstraint(
            'SinavID', 'DerslikKodu', 'OgrenciNo', name='PK_SinavDerslikOgrenci')
    )


def downgrade() -> None:
    """Downgrade schema."""
    op.drop_table('SinavDerslikOgrenci')
